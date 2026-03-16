---
name: disk-analyzer
description: Analyzes disk usage across all drives and reports the largest files and folders
user-invocable: true
---

## Triggers
- "disk usage"
- "how much space do I have"
- "what's using my disk"
- "storage report"
- "find large files"
- "disk space"

## Instructions

When the user asks about disk usage or storage:

### Step 1: Run Analysis
```bash
powershell.exe -ExecutionPolicy Bypass -File "/mnt/c/Users/san/Desktop/OpenClaw Automation/scripts/disk-analysis.ps1" -TopN 30
```

For a deeper scan, use `-TopN 50` or higher if the user asks for more detail.

### Step 2: Report Results
Present clearly:
1. **Drive summary table** -- each drive with free/used/total GB and usage percentage
2. **Top largest files** -- file path and size in GB
3. **Top folders by size** -- which directories are consuming the most space

### Step 3: Recommendations
Based on the results, suggest:
- Large files that might be deletable (old downloads, installers, disk images)
- Folders that are unusually large
- Whether a temp cleanup or duplicate scan would help

## Parameters
- `-TopN` -- number of largest files to report (default: 30)
- `-Verbose` -- show additional detail

## Notes
- This is a read-only analysis -- nothing is modified or deleted
- Scanning all drives can take a few minutes on large systems
- System files and protected directories may be skipped silently
