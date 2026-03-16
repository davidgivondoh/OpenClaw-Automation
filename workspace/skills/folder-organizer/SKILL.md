---
name: folder-organizer
description: Organizes files in a folder into categorized subfolders by file type
user-invocable: true
---

## Triggers
- "organize downloads"
- "organize my files"
- "sort my downloads"
- "clean up downloads"
- "organize folder"

## Instructions

When the user asks to organize a folder:

### Step 1: Determine Target Folder
Ask which folder to organize, or default to Downloads (`C:\Users\san\Downloads`).

### Step 2: Preview (Dry Run)
```bash
powershell.exe -ExecutionPolicy Bypass -File "/mnt/c/Users/san/Desktop/OpenClaw Automation/scripts/organize-folder.ps1" -FolderPath "FOLDER_PATH" -DryRun
```

### Step 3: Report Preview
Show the user:
- Total files that would be moved
- Breakdown by category (e.g., "12 Images, 5 Documents, 3 Archives")
- Example moves (source -> destination)

### Step 4: Confirm
Ask: "Ready to organize X files into category folders?"

### Step 5: Execute (only after confirmation)
```bash
powershell.exe -ExecutionPolicy Bypass -File "/mnt/c/Users/san/Desktop/OpenClaw Automation/scripts/organize-folder.ps1" -FolderPath "FOLDER_PATH"
```

### Step 6: Report Results
- Files moved per category
- Any failures

## Categories
Files are sorted into these subfolders:

| Subfolder | Extensions |
|-----------|------------|
| Images | .jpg .jpeg .png .gif .bmp .tiff .webp .heic |
| Videos | .mp4 .mkv .avi .mov .wmv .flv .webm |
| Documents | .pdf .docx .doc .xlsx .xls .pptx .ppt .txt .md .csv .odt |
| Archives | .zip .rar .7z .tar .gz .bz2 .iso |
| Audio | .mp3 .wav .flac .aac .ogg .m4a |
| Apps | .exe .msi .appx |
| Scripts | .ps1 .bat .cmd .sh .py .js .ts |
| Misc | Everything else |

## Safety
- Only moves files -- never renames or deletes
- Only processes files in the root of the target folder (not subfolders)
- Creates category subfolders only when needed
