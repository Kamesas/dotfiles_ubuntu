---
name: photo-video-organizer
description: Organize, clean up, dedupe, sort and rename photo and video folders. Use when Alex asks to sort photos/videos, clean a phone or camera backup, find duplicate or bad photos, split a messy media folder, make contact sheets, or name videos by content.
---

# Photo and video organizer

Work on any photo/video folder. This workflow came from cleaning `/mnt/d/PhotoVideo` (linked as `~/photo_video`) on the WSL HP.

## Safety

- Never delete on the first pass. Move files to `_To_delete/bad/` or `_To_delete/duplicates/`, with a day subfolder (`DD.MM.YYYY/`) inside.
- Delete `_To_delete` permanently only after Alex says yes.
- Validate every move in a small Python script before running it: check all sources exist, destinations do not exist, and no kept file is left unclassified. Stop on any error.
- Do not write scratch files inside the photo folder. Use `/tmp/opencode/` or Windows `C:\Users\alex\AppData\Local\Temp\`.
- Do not rename or move the `~/photo_video` symlink itself.

## Folders and people

- On the WSL HP, `~/photo_video` points to `/mnt/d/PhotoVideo`. Its Windows path is `D:\PhotoVideo`.
- Alex is the bald man. His wife has shoulder-length blonde hair and often wears a pink shirt or a white `FLORIDA` shirt. His daughter is the younger girl with braids or a black tank top. Never label his daughter as his wife.
- Alex's two brothers appear at the start of `70mai-oldest` ride-02: two men near the blue car and silver SUV, one in a dark blue shirt and one in a light shirt.
- Phone files often look like `20260815_151640.jpg`, `Screenshot_...`, `Drawing_assist_...`.

## Workflow

### 1. Inspect

- Check size, file count, extensions and files per subfolder: `du -sh`, `find . -type f | wc -l`.
- Check the date spread from names or EXIF.
- Check exact duplicates first: `find . -type f -exec sha256sum {} + | sort`. Exact copies are rare; most repeats are bursts.

### 2. Make contact sheets

- Copy `scripts/contact_sheet.ps1` to Windows temp, then run it with Windows paths:
  ```sh
  cp scripts/contact_sheet.ps1 /mnt/c/Users/alex/AppData/Local/Temp/
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File 'C:\Users\alex\AppData\Local\Temp\contact_sheet.ps1' -Root 'D:\PhotoVideo\s23-backup-2026-08-16' -OutDir 'C:\Users\alex\AppData\Local\Temp\sheets'
  ```
- It makes 5x4 sheets of 20 labeled thumbnails per folder. View the sheets with the `read` tool (it can see images).
- For videos, pull frames with ffmpeg into a Windows temp folder, then run the same script on that folder.

### 3. Classify

- **bad** = unusable or accidental: blank wall, ceiling, floor, close-up of hair, empty room, dark/blurry movie-screen shots, blank video clips, ceiling fixtures.
- **duplicates** = good photos that repeat a burst, pose or scene. Keep 1–2 best and move the rest here. Do not put good burst shots in `bad`.
- A low-res copy of a kept photo goes in `duplicates`.
- Look at every thumbnail before moving it. Small sheets hide quality.

### 4. Sort and name

- One folder per day: `DD.MM.YYYY-short-event`. The user wants Ukrainian date order: day.month.year. Example: `15.08.2026-cinema-mall-event/`.
- For a busy day, add numbered subfolders in time order: `1-home/`, `2-mall/`, `3-cinema/`, `4-event/`. Name them from what you saw.
- Files: `DD.MM.YYYY_HHMMSS_short-slug.ext`. Example: `15.08.2026_151640_ice-cream.jpg`. Use lowercase words with hyphens.
- Existing ISO dates (`YYYY-MM-DD`) or compact phone dates (`YYYYMMDD_`) can be converted with `python3 scripts/rename_dates.py <root>`. Check the printed count after.
- Videos: read duration and size with `ffprobe`, pull 3–4 frames with ffmpeg, look at them, then rename `DD.MM.YYYY_HHMMSS_slug.mp4`. Put blank/accidental clips in `_To_delete/bad/DD.MM.YYYY/`.
- Remove a day folder that becomes empty.

### 5. Report

- Say how many files are kept per folder, how many went to `bad` vs `duplicates`, and sizes.
- Mention anything odd, like two videos with the same start time but different lengths.
- Offer to restore from `duplicates` or permanently delete `_To_delete`. Wait for a clear yes before deleting.

## Tools on the WSL HP

- ffmpeg, ffprobe and ffplay are in `~/.local/bin`, linked to `~/.local/opt/ffmpeg`.
- If missing, download a static build (no sudo needed):
  ```sh
  mkdir -p /tmp/opencode/ffmpeg_dl ~/.local/opt/ffmpeg
  curl -sSL -o /tmp/opencode/ffmpeg_dl/ffmpeg.tar.xz https://johnvansickle.com/ffmpeg/releases/ffmpeg-release-amd64-static.tar.xz
  tar -xJf /tmp/opencode/ffmpeg_dl/ffmpeg.tar.xz --strip-components=1 -C ~/.local/opt/ffmpeg
  ln -sf ~/.local/opt/ffmpeg/ffmpeg ~/.local/bin/ffmpeg
  ln -sf ~/.local/opt/ffmpeg/ffprobe ~/.local/bin/ffprobe
  ln -sf ~/.local/opt/ffmpeg/ffplay ~/.local/bin/ffplay
  ```
- Useful ffmpeg commands:
  ```sh
  # duration, size and codec
  ffprobe -v error -show_entries format=duration:stream=width,height,codec_name -of default=noprint_wrappers=1 file.mp4

  # grab one frame scaled and padded to 350x230
  ffmpeg -v error -ss 0.5 -i file.mp4 -frames:v 1 -vf 'scale=350:230:force_original_aspect_ratio=decrease,pad=350:230:(ow-iw)/2:(oh-ih)/2:color=0x202020' -q:v 3 -y frame.jpg
  ```
- For preview frames, take points at about 10%, 50% and 85% of the video length.
- Python 3 exists. PIL and ImageMagick may not be installed. Windows PowerShell `System.Drawing` can read images and draw sheets; pass Windows paths to it.
- `ffmpeg`, `ffprobe` and `powershell.exe` work from WSL. `read` can open the generated `.jpg` sheets.
