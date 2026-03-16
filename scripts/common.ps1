function Get-LogPath {
    $logRoot = Join-Path $env:USERPROFILE ".openclaw\logs\pc-cleaner"
    if (-not (Test-Path $logRoot)) { New-Item -Path $logRoot -ItemType Directory -Force | Out-Null }
    return $logRoot
}

function Write-Log {
    param(
        [string]$Message,
        [string]$Level = "INFO"
    )
    $logPath = Join-Path (Get-LogPath) "pc-cleaner.log"
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$timestamp] [$Level] $Message"
    Add-Content -Path $logPath -Value $line
    Write-Output $line
}

function Ensure-Trash {
    $trash = Join-Path $env:USERPROFILE ".openclaw\pc-cleaner-trash"
    if (-not (Test-Path $trash)) { New-Item -Path $trash -ItemType Directory -Force | Out-Null }
    return $trash
}

function Move-ToTrash {
    param(
        [Parameter(Mandatory=$true)] [string]$Path,
        [switch]$DryRun
    )
    $trashRoot = Ensure-Trash
    $relative = (Resolve-Path $Path).Path.TrimStart($env:SystemDrive + '\') -replace '[:\\]','_'
    if ([string]::IsNullOrEmpty($relative)) { $relative = "root" }
    $target = Join-Path $trashRoot $relative
    if ($DryRun) {
        Write-Log "DRYRUN: Move '$Path' -> '$target'" "DRYRUN"
        return $true
    }
    try {
        $targetDir = Split-Path -Path $target -Parent
        if (-not (Test-Path $targetDir)) { New-Item -Path $targetDir -ItemType Directory -Force | Out-Null }
        Move-Item -Path $Path -Destination $target -Force -ErrorAction Stop
        Write-Log "Moved '$Path' to staging trash '$target'"
        return $true
    } catch {
        Write-Log "Failed to move '$Path' to trash: $_" "ERROR"
        return $false
    }
}
