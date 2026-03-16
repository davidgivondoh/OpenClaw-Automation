param(
    [switch]$DryRun,
    [switch]$Verbose
)

. "$PSScriptRoot\common.ps1"

$targets = @()
$targets += $env:TEMP
$targets += "$env:SystemRoot\Temp"
$targets += "$env:LOCALAPPDATA\Temp"
$targets += "$env:USERPROFILE\AppData\Local\Microsoft\Windows\WebCache"

$browserCache = @(
    "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache",
    "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Code Cache",
    "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache",
    "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles",
    "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data\Default\Cache"
)
$targets += $browserCache

$moreTargets = @(
    "$env:LOCALAPPDATA\Packages",
    "$env:LOCALAPPDATA\Microsoft\Windows\INetCache",
    "$env:LOCALAPPDATA\Microsoft\Windows\Explorer"
)
$targets += $moreTargets

$itemsToRemove = @()
foreach ($path in $targets | Get-Unique) {
    if (-not $path) { continue }
    if (-not (Test-Path $path)) { continue }
    try {
        $childItems = Get-ChildItem -Path $path -Force -Recurse -ErrorAction SilentlyContinue
        foreach ($item in $childItems) {
            if ($item.PSIsContainer) { continue }
            $ageDays = (New-TimeSpan -Start $item.LastWriteTime -End (Get-Date)).Days
            $include = $true
            if ($item.Extension -ieq '.log' -and $ageDays -lt 30) { $include = $false }
            if ($ageDays -lt 7) { $include = $false }
            if ($include) { $itemsToRemove += $item }
        }
    } catch {
        Write-Log "Skipped path '$path' due to error: $_" "WARN"
    }
}

if ($itemsToRemove.Count -eq 0) {
    Write-Log "No candidate files found for cleanup." "INFO"
    return
}

Write-Log "Found $($itemsToRemove.Count) candidate files for cleanup." "INFO"
if ($DryRun) { Write-Log "Dry run enabled; no files will be moved." "INFO" }

$totalSize = 0
$successCount = 0
$failCount = 0
foreach ($item in $itemsToRemove | Sort-Object Length -Descending) {
    $totalSize += $item.Length
    if ($DryRun) {
        Write-Log "DRYRUN: Remove '$($item.FullName)' ($([math]::Round($item.Length / 1MB, 2)) MB)" "DRYRUN"
        continue
    }
    if (Move-ToTrash -Path $item.FullName -DryRun:$false) {
        $successCount++
    } else {
        $failCount++
    }
}

Write-Log "Cleanup complete. Moved $successCount files; failed $failCount files; estimated size $([math]::Round($totalSize / 1MB, 2)) MB." "INFO"
if ($Verbose -or $DryRun) {
    Write-Log "Staging trash location: $(Ensure-Trash)" "INFO"
}
