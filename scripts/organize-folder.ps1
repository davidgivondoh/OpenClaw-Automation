param(
    [Parameter(Mandatory=$true)] [string]$FolderPath,
    [switch]$DryRun,
    [switch]$DetailedLog
)

. "$PSScriptRoot\common.ps1"

if (-not (Test-Path $FolderPath)) {
    Write-Log "Folder not found: $FolderPath" "ERROR"
    throw "Folder not found: $FolderPath"
}

$categories = @{
    "Images" = @('.jpg','.jpeg','.png','.gif','.bmp','.tiff','.webp','.heic')
    "Videos" = @('.mp4','.mkv','.avi','.mov','.wmv','.flv','.webm')
    "Documents" = @('.pdf','.docx','.doc','.xlsx','.xls','.pptx','.ppt','.txt','.md','.csv','.odt')
    "Archives" = @('.zip','.rar','.7z','.tar','.gz','.bz2','.iso')
    "Audio" = @('.mp3','.wav','.flac','.aac','.ogg','.m4a')
    "Apps" = @('.exe','.msi','.appx')
    "Scripts" = @('.ps1','.bat','.cmd','.sh','.py','.js','.ts')
    "Misc" = @()
}

$files = Get-ChildItem -Path $FolderPath -File -ErrorAction SilentlyContinue
if ($files.Count -eq 0) {
    Write-Log "No files to organize in $FolderPath" "INFO"
    return
}

$moved = 0
foreach ($file in $files) {
    $ext = $file.Extension.ToLowerInvariant()
    $destCat = "Misc"
    foreach ($cat in $categories.Keys) {
        if ($categories[$cat] -contains $ext) { $destCat = $cat; break }
    }
    $dest = Join-Path $FolderPath $destCat
    if (-not (Test-Path $dest)) { if (-not $DryRun) { New-Item -Path $dest -ItemType Directory | Out-Null } }
    $targetPath = Join-Path $dest $file.Name
    if ($DryRun) {
        Write-Log "DRYRUN: Move '$($file.FullName)' -> '$targetPath'" "DRYRUN"
    } else {
        try {
            Move-Item -Path $file.FullName -Destination $targetPath -Force -ErrorAction Stop
            $moved++
            if ($DetailedLog) { Write-Log "Moved '$($file.FullName)' -> '$targetPath'" "INFO" }
        } catch {
            Write-Log "Failed to move '$($file.FullName)': $_" "WARN"
        }
    }
}

Write-Log "Organize complete. Files moved: $moved" "INFO"
