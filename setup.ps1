# OpenClaw Automation - Setup Script
# Run this in PowerShell as Administrator

param(
    [switch]$SkipWSL
)

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  OpenClaw Automation Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# --- Step 1: Check prerequisites ---
Write-Host "[1/5] Checking prerequisites..." -ForegroundColor Yellow

$winVer = [System.Environment]::OSVersion.Version
if ($winVer.Build -lt 19041) {
    Write-Host "ERROR: Windows 10 version 2004+ or Windows 11 is required for WSL2." -ForegroundColor Red
    exit 1
}
Write-Host "  Windows version: OK ($($winVer.ToString()))" -ForegroundColor Green

$psVer = $PSVersionTable.PSVersion
if ($psVer.Major -lt 5) {
    Write-Host "ERROR: PowerShell 5.1+ is required." -ForegroundColor Red
    exit 1
}
Write-Host "  PowerShell version: OK ($($psVer.ToString()))" -ForegroundColor Green

# --- Step 2: Install WSL2 if needed ---
if (-not $SkipWSL) {
    Write-Host ""
    Write-Host "[2/5] Setting up WSL2..." -ForegroundColor Yellow

    $wslInstalled = $false
    try {
        $wslStatus = wsl --status 2>&1
        if ($LASTEXITCODE -eq 0) { $wslInstalled = $true }
    } catch {}

    if (-not $wslInstalled) {
        Write-Host "  Installing WSL2 with Ubuntu 24.04..." -ForegroundColor White
        Write-Host "  This may require a restart." -ForegroundColor White
        wsl --install -d Ubuntu-24.04
        Write-Host ""
        Write-Host "  WSL2 installed. If prompted, restart your PC and run this script again." -ForegroundColor Yellow
        Write-Host "  After restart, open Ubuntu from Start Menu to finish Linux setup." -ForegroundColor Yellow
    } else {
        Write-Host "  WSL2 is already installed." -ForegroundColor Green

        $hasUbuntu = wsl -l -q 2>&1 | Select-String -Pattern "Ubuntu"
        if (-not $hasUbuntu) {
            Write-Host "  Installing Ubuntu 24.04..." -ForegroundColor White
            wsl --install -d Ubuntu-24.04
        } else {
            Write-Host "  Ubuntu is already available." -ForegroundColor Green
        }
    }
} else {
    Write-Host ""
    Write-Host "[2/5] Skipping WSL2 setup (--SkipWSL flag used)" -ForegroundColor Gray
}

# --- Step 3: Create directory structure ---
Write-Host ""
Write-Host "[3/5] Creating directory structure..." -ForegroundColor Yellow

$dirs = @(
    "$env:USERPROFILE\.openclaw\logs\pc-cleaner",
    "$env:USERPROFILE\.openclaw\pc-cleaner-trash"
)
foreach ($dir in $dirs) {
    if (-not (Test-Path $dir)) {
        New-Item -Path $dir -ItemType Directory -Force | Out-Null
        Write-Host "  Created: $dir" -ForegroundColor Green
    } else {
        Write-Host "  Exists:  $dir" -ForegroundColor Gray
    }
}

# --- Step 4: Verify scripts ---
Write-Host ""
Write-Host "[4/5] Verifying scripts..." -ForegroundColor Yellow

$scriptDir = Join-Path $PSScriptRoot "scripts"
$requiredScripts = @(
    "common.ps1",
    "clear-temp.ps1",
    "find-duplicates.ps1",
    "organize-folder.ps1",
    "disk-analysis.ps1",
    "run-all.ps1"
)

$allPresent = $true
foreach ($script in $requiredScripts) {
    $path = Join-Path $scriptDir $script
    if (Test-Path $path) {
        Write-Host "  Found: $script" -ForegroundColor Green
    } else {
        Write-Host "  MISSING: $script" -ForegroundColor Red
        $allPresent = $false
    }
}

# --- Step 5: Verify workspace ---
Write-Host ""
Write-Host "[5/5] Verifying OpenClaw workspace..." -ForegroundColor Yellow

$workspaceDir = Join-Path $PSScriptRoot "workspace"
$workspaceFiles = @(
    "SOUL.md",
    "USER.md",
    "openclaw.json",
    "skills\temp-cleaner\SKILL.md",
    "skills\duplicate-finder\SKILL.md",
    "skills\folder-organizer\SKILL.md",
    "skills\disk-analyzer\SKILL.md",
    "skills\full-cleanup\SKILL.md"
)

foreach ($file in $workspaceFiles) {
    $path = Join-Path $workspaceDir $file
    if (Test-Path $path) {
        Write-Host "  Found: workspace\$file" -ForegroundColor Green
    } else {
        Write-Host "  MISSING: workspace\$file" -ForegroundColor Red
        $allPresent = $false
    }
}

# --- Summary ---
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
if ($allPresent) {
    Write-Host "  Setup complete!" -ForegroundColor Green
} else {
    Write-Host "  Setup complete with warnings." -ForegroundColor Yellow
    Write-Host "  Some files are missing. Check above." -ForegroundColor Yellow
}
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor White
Write-Host "  1. Open Ubuntu (WSL2) and install OpenClaw:" -ForegroundColor White
Write-Host "     curl -fsSL https://openclaw.ai/install.sh | bash" -ForegroundColor Gray
Write-Host "     openclaw onboard --install-daemon" -ForegroundColor Gray
Write-Host ""
Write-Host "  2. Edit workspace\openclaw.json:" -ForegroundColor White
Write-Host "     - Set your phone number in channels.whatsapp.allowFrom" -ForegroundColor Gray
Write-Host "     - Set your timezone in cron jobs" -ForegroundColor Gray
Write-Host ""
Write-Host "  3. Link WhatsApp:" -ForegroundColor White
Write-Host "     openclaw channels login --channel whatsapp" -ForegroundColor Gray
Write-Host ""
Write-Host "  4. Start the gateway:" -ForegroundColor White
Write-Host "     openclaw gateway" -ForegroundColor Gray
Write-Host ""
Write-Host "  5. Test by sending 'clean my pc' on WhatsApp!" -ForegroundColor White
Write-Host ""
