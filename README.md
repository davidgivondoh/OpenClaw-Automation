# OpenClaw Automation

A Windows PC automation toolkit powered by [OpenClaw](https://github.com/openclaw/openclaw) -- the open-source AI personal assistant. Clean your PC, organize your files, and automate maintenance from your phone via WhatsApp or Telegram.

---

## What It Does

| Skill | What It Does | Trigger Examples |
|-------|-------------|-----------------|
| **Temp Cleaner** | Removes temp files, browser caches, old logs, crash dumps | "clean temp files", "clear cache" |
| **Duplicate Finder** | Finds duplicate files using SHA-256 hashing | "find duplicates", "duplicate scan" |
| **Folder Organizer** | Sorts files into categorized subfolders by type | "organize downloads", "sort my files" |
| **Disk Analyzer** | Reports drive usage and largest files | "disk usage", "find large files" |
| **Full Cleanup** | Runs all modules in sequence | "full cleanup", "clean everything" |

---

## Quick Start

### 1. Run Setup

```powershell
# PowerShell (Admin)
powershell -ExecutionPolicy Bypass -File "setup.ps1"
```

This will:
- Check prerequisites (Windows 10/11, PowerShell 5.1+)
- Install WSL2 + Ubuntu if needed
- Create log and trash directories
- Verify all scripts and workspace files

### 2. Install OpenClaw (inside WSL2 Ubuntu)

```bash
curl -fsSL https://openclaw.ai/install.sh | bash
openclaw onboard --install-daemon
```

### 3. Configure

Edit [workspace/openclaw.json](workspace/openclaw.json):
- Set your phone number: `channels.whatsapp.allowFrom`
- Set your timezone in cron jobs
- Enable/disable Telegram if needed

### 4. Connect WhatsApp

```bash
openclaw channels login --channel whatsapp
# Scan the QR code with your phone
```

### 5. Start

```bash
openclaw gateway
```

Send **"clean my pc"** on WhatsApp. Done.

---

## Standalone Usage (Without OpenClaw)

You can run the PowerShell scripts directly without OpenClaw:

```powershell
# Preview what would be cleaned (dry run)
powershell -ExecutionPolicy Bypass -File "scripts/clear-temp.ps1" -DryRun
powershell -ExecutionPolicy Bypass -File "scripts/find-duplicates.ps1" -DryRun
powershell -ExecutionPolicy Bypass -File "scripts/organize-folder.ps1" -FolderPath "$env:USERPROFILE\Downloads" -DryRun
powershell -ExecutionPolicy Bypass -File "scripts/disk-analysis.ps1" -TopN 30

# Full cleanup (dry run)
powershell -ExecutionPolicy Bypass -File "scripts/run-all.ps1" -DryRun

# Execute for real (after reviewing dry run)
powershell -ExecutionPolicy Bypass -File "scripts/clear-temp.ps1"
powershell -ExecutionPolicy Bypass -File "scripts/run-all.ps1" -DryRun:$false -Confirm
```

---

## Automated Schedules

Pre-configured cron jobs in [openclaw.json](workspace/openclaw.json):

| Schedule | Task | Report To |
|----------|------|-----------|
| Daily at 7 AM | Clear temp files | WhatsApp |
| Weekly (Monday 6 AM) | Full maintenance pass | WhatsApp |
| Monthly (1st at 6 AM) | Deep disk analysis (top 50 files) | WhatsApp |

Results are sent directly to your phone. No interaction needed.

---

## How It Works

### Architecture

```
Your Phone (WhatsApp/Telegram)
        |
        v
  OpenClaw Gateway (WSL2, port 18789)
        |
        v
  AI Agent (reads SOUL.md + SKILL.md files)
        |
        v
  PowerShell Scripts (Windows native)
        |
        v
  Your PC (temp files, folders, drives)
```

### Skills System

Each skill is a [SKILL.md](workspace/skills/) file that teaches the AI agent how to use a specific script. The agent reads the skill, understands the parameters, runs dry-run first, shows results, and asks for confirmation before executing.

### Safety

- **Dry run first** -- always previews changes before executing
- **Staging trash** -- deleted files held at `%USERPROFILE%\.openclaw\pc-cleaner-trash\` for 48 hours
- **SHA-256 hashing** -- duplicate detection uses cryptographic hashes, not filenames
- **No system modifications** -- never touches registry, system files, or installed programs
- **Full logging** -- every action logged to `%USERPROFILE%\.openclaw\logs\pc-cleaner\`
- **Organize only moves** -- folder organizer never renames or deletes files

---

## Project Structure

```
OpenClaw Automation/
  scripts/                          # PowerShell maintenance scripts
    common.ps1                      #   Shared utilities (logging, trash)
    clear-temp.ps1                  #   Temp/cache cleanup
    find-duplicates.ps1             #   Duplicate file detection
    organize-folder.ps1             #   Folder organization by type
    disk-analysis.ps1               #   Drive and file size analysis
    run-all.ps1                     #   Run all modules
  workspace/                        # OpenClaw agent workspace
    SOUL.md                         #   Agent personality and behavior rules
    USER.md                         #   User preferences and system info
    openclaw.json                   #   Gateway, channels, cron, skills config
    memory/                         #   Agent memory (auto-populated)
    skills/                         #   Skill definitions
      temp-cleaner/SKILL.md
      duplicate-finder/SKILL.md
      folder-organizer/SKILL.md
      disk-analyzer/SKILL.md
      full-cleanup/SKILL.md
  setup.ps1                         # One-click setup script
  README.md                         # This file
```

---

## File Categories (Folder Organizer)

| Subfolder | Extensions |
|-----------|------------|
| Images | `.jpg` `.jpeg` `.png` `.gif` `.bmp` `.tiff` `.webp` `.heic` |
| Videos | `.mp4` `.mkv` `.avi` `.mov` `.wmv` `.flv` `.webm` |
| Documents | `.pdf` `.docx` `.doc` `.xlsx` `.xls` `.pptx` `.ppt` `.txt` `.md` `.csv` `.odt` |
| Archives | `.zip` `.rar` `.7z` `.tar` `.gz` `.bz2` `.iso` |
| Audio | `.mp3` `.wav` `.flac` `.aac` `.ogg` `.m4a` |
| Apps | `.exe` `.msi` `.appx` |
| Scripts | `.ps1` `.bat` `.cmd` `.sh` `.py` `.js` `.ts` |
| Misc | Everything else |

---

## Customization

### Add Your Own Skills

Create a new folder in `workspace/skills/` with a `SKILL.md` file:

```markdown
---
name: my-custom-skill
description: What this skill does
user-invocable: true
---

## Triggers
- "natural language phrase that activates this"

## Instructions
Steps the AI agent should follow...
```

### Change Personality

Edit [workspace/SOUL.md](workspace/SOUL.md) to adjust the agent's tone, boundaries, and behavior.

### Change Preferences

Edit [workspace/USER.md](workspace/USER.md) to update your system info, key folders, and cleanup rules.

---

## Requirements

- Windows 10 (2004+) or Windows 11
- PowerShell 5.1+ (built-in)
- WSL2 + Ubuntu (for OpenClaw gateway)
- Node.js 22+ (installed inside WSL2)
- A WhatsApp or Telegram account (for remote control)
