---
name: full-cleanup
description: Runs all maintenance modules in sequence -- temp cleanup, duplicate scan, folder organization, and disk analysis
user-invocable: true
---

## Triggers
- "full cleanup"
- "run all maintenance"
- "complete pc cleanup"
- "maintenance run"
- "clean everything"

## Instructions

When the user asks for a full cleanup or complete maintenance run:

### Step 1: Announce
Tell the user: "Starting full maintenance run. I'll preview everything first before making any changes."

### Step 2: Run Full Dry Run
```bash
powershell.exe -ExecutionPolicy Bypass -File "/mnt/c/Users/san/Desktop/OpenClaw Automation/scripts/run-all.ps1" -DryRun
```

### Step 3: Summarize All Findings
Present a consolidated report:

**Temp/Cache Cleanup:**
- X files found, Y MB recoverable

**Duplicate Files:**
- X duplicate groups found, Y MB recoverable

**Folder Organization:**
- X files in Downloads can be organized into categories

**Disk Usage:**
- Drive summary with free/used/total
- Top space consumers

### Step 4: Ask for Confirmation
"Here's the full picture. Would you like me to proceed with cleanup and organization?"

### Step 5: Execute (only after confirmation)
```bash
powershell.exe -ExecutionPolicy Bypass -File "/mnt/c/Users/san/Desktop/OpenClaw Automation/scripts/run-all.ps1" -DryRun:$false -Confirm
```

### Step 6: Final Report
- Total files cleaned
- Total space freed
- Files organized
- Duplicates flagged
- Any errors or skipped items
- Staging trash reminder (48-hour hold)

## Scheduled Use
This skill is designed to run on a cron schedule:
- **Weekly (Monday 6 AM):** Full maintenance pass with results sent via WhatsApp/Telegram
- When running via cron, execute dry-run, then proceed automatically (no user confirmation needed for scheduled runs), but always send the report to the messaging channel

## Modules Run (in order)
1. `clear-temp.ps1` -- temp files and caches
2. `find-duplicates.ps1` -- duplicate detection in Downloads and Documents
3. `organize-folder.ps1` -- sort Downloads into categories
4. `disk-analysis.ps1` -- storage report
