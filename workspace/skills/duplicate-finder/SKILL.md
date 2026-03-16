---
name: duplicate-finder
description: Finds duplicate files by SHA-256 hash comparison and reports recoverable space
user-invocable: true
---

## Triggers
- "find duplicates"
- "find duplicate files"
- "check for duplicates"
- "duplicate scan"

## Instructions

When the user asks to find duplicate files:

### Step 1: Determine Target
Ask the user which folders to scan, or default to Downloads and Documents.

### Step 2: Scan (Dry Run)
```bash
powershell.exe -ExecutionPolicy Bypass -File "/mnt/c/Users/san/Desktop/OpenClaw Automation/scripts/find-duplicates.ps1" -TargetPaths "TARGET_PATHS" -DryRun
```

Replace TARGET_PATHS with the user's chosen folders (comma-separated), using Windows paths like:
- `C:\Users\san\Downloads`
- `C:\Users\san\Documents`

### Step 3: Report
Present the results clearly:
- Number of duplicate groups found
- Total recoverable space (MB/GB)
- For each group: file count, size, and file paths

### Step 4: Handle Deletion (only if requested)
If the user wants to remove duplicates:
1. Explain that the most recently modified copy in each group will be kept
2. Ask for explicit confirmation
3. Run with -Delete flag:

```bash
powershell.exe -ExecutionPolicy Bypass -File "/mnt/c/Users/san/Desktop/OpenClaw Automation/scripts/find-duplicates.ps1" -TargetPaths "TARGET_PATHS" -Delete
```

### Step 5: Report Results
- Number of duplicates removed
- Space recovered
- Remind user files are in staging trash for 48 hours

## How It Works
- Uses SHA-256 cryptographic hashing -- no false positives from filename matching
- Compares file content, not names or dates
- When deleting, keeps the most recently modified copy
- Deleted files go to staging trash, not permanent deletion

## Parameters
- `-TargetPaths` -- folders to scan (default: Downloads, Documents)
- `-DryRun` -- preview without changes
- `-Delete` -- move duplicates to staging trash
- `-MaxFilesPerGroup` -- max files shown per group in report (default: 5)
