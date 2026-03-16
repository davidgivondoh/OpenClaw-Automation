param(
    [switch]$DryRun = $true,
    [switch]$Confirm
)

Write-Output "Running PC Cleaner Full Cleanup. DryRun=$DryRun"

$clearArgs = "-DryRun" 
if (-not $DryRun) { $clearArgs = "" }

powershell -ExecutionPolicy Bypass -File "./scripts/clear-temp.ps1" $clearArgs
powershell -ExecutionPolicy Bypass -File "./scripts/find-duplicates.ps1" -TargetPaths "$env:USERPROFILE\Downloads","$env:USERPROFILE\Documents" -DryRun:$DryRun
powershell -ExecutionPolicy Bypass -File "./scripts/organize-folder.ps1" -FolderPath "$env:USERPROFILE\Downloads" -DryRun:$DryRun
powershell -ExecutionPolicy Bypass -File "./scripts/disk-analysis.ps1" -TopN 30

if (-not $DryRun -and $Confirm) {
    Write-Output "Full cleanup run complete. Check logs in $env:USERPROFILE\.openclaw\logs\pc-cleaner\pc-cleaner.log"
}
