param(
    [string[]]$TargetPaths = @("$env:USERPROFILE\Downloads", "$env:USERPROFILE\Documents"),
    [switch]$DryRun,
    [switch]$Delete,
    [int]$MaxFilesPerGroup = 5
)

. "$PSScriptRoot\common.ps1"

$foundFiles = @()
foreach ($path in $TargetPaths) {
    if (-not $path) { continue }
    if (-not (Test-Path $path)) {
        Write-Log "Target path not found: $path" "WARN"
        continue
    }
    try {
        $foundFiles += Get-ChildItem -Path $path -File -Recurse -ErrorAction SilentlyContinue
    } catch {
        Write-Log "Error scanning ${path}: ${_}" "ERROR"
    }
}

if ($foundFiles.Count -eq 0) {
    Write-Log "No files found in target paths." "INFO"
    return
}

Write-Log "Hashing $($foundFiles.Count) files for duplicates (this may take a while)" "INFO"
$hashTable = @{}
foreach ($file in $foundFiles) {
    try {
        $hash = Get-FileHash -Algorithm SHA256 -Path $file.FullName -ErrorAction Stop | Select-Object -ExpandProperty Hash
        if (-not $hashTable.ContainsKey($hash)) { $hashTable[$hash] = @() }
        $hashTable[$hash] += $file
    } catch {
        Write-Log "Failed to hash $($file.FullName): $_" "WARN"
    }
}

$duplicates = $hashTable.Values | Where-Object { $_.Count -gt 1 }
if ($duplicates.Count -eq 0) {
    Write-Log "No duplicate files found." "INFO"
    return
}

$totalDupSize = 0
$duplicateReport = @()
$groupId = 1
foreach ($group in $duplicates) {
    $groupSize = ($group | Measure-Object -Property Length -Sum).Sum
    $totalDupSize += $groupSize - ($group | Select-Object -First 1).Length
    $report = [pscustomobject]@{
        GroupId = $groupId
        Count   = $group.Count
        SizeMB  = [math]::Round($groupSize / 1MB, 2)
        Files   = ($group | Select-Object -First $MaxFilesPerGroup | ForEach-Object { $_.FullName }) -join "`n"
    }
    $duplicateReport += $report
    $groupId++
}

Write-Log "Found $($duplicates.Count) duplicate groups, estimated recoverable space $([math]::Round($totalDupSize / 1MB, 2)) MB." "INFO"
foreach ($grp in $duplicateReport) {
    Write-Log "Duplicate Group $($grp.GroupId): $($grp.Count) files, total $($grp.SizeMB) MB" "INFO"
    Write-Log "$($grp.Files)" "INFO"
}

if ($Delete) {
    Write-Log "Duplicate deletion requested. Deleting duplicates while keeping first file in each group." "INFO"
    foreach ($group in $duplicates) {
        $keep = $group | Sort-Object LastWriteTime -Descending | Select-Object -First 1
        $remove = $group | Where-Object { $_.FullName -ne $keep.FullName }
        foreach ($file in $remove) {
            if ($DryRun) {
                Write-Log "DRYRUN: Would delete duplicate $($file.FullName)" "DRYRUN"
                continue
            }
            Move-ToTrash -Path $file.FullName -DryRun:$false | Out-Null
        }
    }
    Write-Log "Duplicate delete pass complete." "INFO"
}
