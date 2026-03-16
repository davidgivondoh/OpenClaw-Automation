param(
    [int]$TopN = 30,
    [switch]$Verbose
)

. "$PSScriptRoot\common.ps1"

$drives = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Free -ne $null -and $_.Used -ne $null }
if ($drives.Count -eq 0) {
    Write-Log "No accessible file system drives found." "ERROR"
    return
}

$driveStats = foreach ($drive in $drives) {
    [pscustomobject]@{
        Name = $drive.Name
        Root = $drive.Root
        FreeGB = [math]::Round($drive.Free / 1GB, 2)
        UsedGB = [math]::Round(($drive.Used) / 1GB, 2)
        TotalGB = [math]::Round(($drive.Used + $drive.Free) / 1GB, 2)
        UsagePercent = [math]::Round(($drive.Used / ($drive.Used + $drive.Free)) * 100, 2)
    }
}

Write-Log "Drive Usage:" "INFO"
$driveStats | Sort-Object -Property UsagePercent -Descending | Format-Table -AutoSize | Out-String | ForEach-Object { Write-Log $_ "INFO" }

$allFiles = @()
foreach ($drive in $drives) {
    try {
        $allFiles += Get-ChildItem -Path $drive.Root -Recurse -File -ErrorAction SilentlyContinue
    } catch {
        Write-Log "Error enumerating $($drive.Root): $_" "WARN"
    }
}

if ($allFiles.Count -eq 0) {
    Write-Log "No files found for disk analysis." "INFO"
    return
}

$topFiles = $allFiles | Sort-Object -Property Length -Descending | Select-Object -First $TopN
Write-Log "Top $TopN largest files:" "INFO"
foreach ($f in $topFiles) {
    Write-Log "${($f.FullName)} - $([math]::Round($f.Length / 1GB, 2)) GB" "INFO"
}

$folderSizes = @{}
foreach ($f in $topFiles) {
    $parent = $f.DirectoryName
    if (-not $folderSizes.ContainsKey($parent)) { $folderSizes[$parent] = 0 }
    $folderSizes[$parent] += $f.Length
}

Write-Log "Top folders by size from sample:" "INFO"
$folderSizes.GetEnumerator() | Sort-Object -Property Value -Descending | Select-Object -First $TopN | ForEach-Object {
    Write-Log "$_ - $([math]::Round($_.Value / 1GB, 2)) GB" "INFO"
}
