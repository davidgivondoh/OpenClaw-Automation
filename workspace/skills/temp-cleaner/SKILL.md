---
name: temp-cleaner
description: Cleans Windows temp files, browser caches, old logs, crash dumps, and Windows Update downloads
user-invocable: true
---

## Triggers
- "clean temp files"
- "clear cache"
- "clean my pc"
- "free up space"
- "clear temp"

## Instructions

When the user asks to clean temp files or clear caches, follow these steps:

### Step 1: Dry Run
Run the cleanup script in preview mode to show what would be removed:

```bash
powershell.exe -ExecutionPolicy Bypass -File "/mnt/c/Users/san/Desktop/OpenClaw Automation/scripts/clear-temp.ps1" -DryRun
```

### Step 2: Report
Parse the output and report to the user:
- Number of files that would be removed
- Estimated space that would be freed (in MB or GB)
- Categories of files found (temp, cache, logs, dumps)

### Step 3: Confirm
Ask the user: "Found X files (Y MB). Proceed with cleanup?"

### Step 4: Execute (only after confirmation)
```bash
powershell.exe -ExecutionPolicy Bypass -File "/mnt/c/Users/san/Desktop/OpenClaw Automation/scripts/clear-temp.ps1"
```

### Step 5: Report Results
- Number of files moved to staging trash
- Total space freed
- Any failures or skipped files
- Remind user that files are held in staging trash for 48 hours

## What Gets Cleaned
- User temp (%TEMP%) and System temp (C:\Windows\Temp) -- files older than 7 days
- Browser caches: Chrome, Edge, Firefox, Brave
- Thumbnail cache (thumbcache_*.db)
- .log files older than 30 days
- Crash dumps (CrashDumps, Minidump)
- Windows Update download cache

## What Is Never Touched
- Files less than 7 days old in temp folders
- Application data and user documents
- System-critical files
- Registry
