---
name: dashcam-70mai-editor
description: Edit 70mai dashcam rides on the Lenovo into short 4x 1080p videos — group clips by ride, find stopped parts, cut still time, mute audio, and store each ride in D:\70mai\_Edited with its originals. Triggers when Alex asks to edit 70mai/dashcam videos, shorten long car recordings, make memory clips from D:\70mai on the Lenovo, or organize dashcam rides.
---

# 70mai dashcam editor (Lenovo folder)

Work directly in `D:\70mai` on the Lenovo Windows PC. Do not copy the archive to another machine. It is large: about 65 GB and 600+ clips. Process one ride at a time and report after each batch.

## What Alex wants

- **4x speed** feels good. Do not change it unless he asks.
- **No sound** in 4x videos. Fast audio sounds bad. Mute it.
- **1080p** output. Original clips are 1920x1088; crop to 1920x1080.
- **Cut still time**, especially long stops where the picture does not change. Drop a full clip that never moves from the edited video but keep its original.
- Keep clips in correct order.
- Keep originals untouched. **Never delete** raw clips, broken clips, duplicates, or other files. Move only the clips that belong to the ride being processed.

## Folders on the Lenovo

Top level of `D:\70mai`:

```text
_Edited\        finished rides, one folder per ride
Normal\         main loop clips (FILE...), about 175 clips, 17.3 GB
Event\          emergency clips (EMER...), about 43 clips, 4.5 GB
videoReg\       older copy set, about 97 files, 10.5 GB
3.05.24\        newer trip clips (84)
04.05.2024\     newer trip clips (21)
25.05.2025\     newer trip clips (151)
Я топчик 1\     newer trip clips (13)
video_2025-05-02_*.mp4   three loose clips
```

### `_Edited` layout

Each finished ride is one folder:

```text
D:\70mai\_Edited\ride-06-<short-name>\
  edited\
    ride-06-<short-name>_short-4x-1080p.mp4
  originals\
    FILE...MP4  (and EMER...MP4 if the ride has an event clip)
```

Already done: `ride-01-parking-lot-partial` to `ride-05-parking-lot-partial` (16 originals, 5 edited videos). Continue from `ride-06`.

`Event\` clips are **not** only extras. They often fill missing minutes of the same ride as `Normal\` clips. Always group `Normal` and `Event` together by trailing sequence number.

`videoReg\` has 91 files with the same names as `Normal\`. Treat them as copies. Leave `videoReg` until the end, then compare names and hashes before editing anything there. Do not edit the same clip twice.

### Tools on the Lenovo

- Python 3.12: use `python` (not `python3`; `python3` may be the Windows Store alias).
- `ffmpeg`, `ffprobe` and PowerShell are installed and in PATH.
- Use `$env:USERPROFILE\.claude\skills\dashcam-70mai-editor\scripts\...` for scripts.
- Use Windows paths in PowerShell: `D:\70mai\...`.
- In JSON plan files use forward slashes: `D:/70mai/...` (no backslash escaping).
- Put scratch files (plans, preview sheets) in `$env:TEMP`, not inside `D:\70mai`.

## Clip names and grouping

70mai names look like `FILE20190101-000001-002684.MP4` or `EMER20190101-000203-002771.MP4`:

- `FILE` or `EMER`
- filename clock: `YYYYMMDD-HHMMSS`
- trailing sequence number: `002684`

The camera clock often resets to `2019-01-01 00:00:00` when it loses power. Filename dates can be false. Trust the sequence number and the spacing between clip start times.

Group clips into rides:

1. Run the ride index on `Normal` and `Event`:
   ```powershell
   python "$env:USERPROFILE\.claude\skills\dashcam-70mai-editor\scripts\index_rides.py"
   ```
   It lists clips sorted by sequence number and prints candidate groups with reasons for breaks.
2. One ride = clips in sequence order where the next start time is about 60 s to 2.5 min after the previous start. Event clips can be longer than 60 s.
3. Start a new ride when the sequence number has a gap, the date changes, the time jumps by more than about 2.5 min, or the time goes back (for example to `00:00:01`).
4. A sequence gap or missing clip makes it a partial ride. Add `-partial` to the name, for example `ride-06-parking-lot-partial`.
5. Some remaining clips may continue a finished ride. Check the first sequence number and time against the last clip in that ride's `originals\`. If it continues directly, tell Alex before deciding whether to extend the old ride or start a new one.
6. Look at frames before naming the ride. Use the `photo-video-organizer` skill for contact sheets and family names. Alex's two brothers appear at the start of ride-02: two men near the blue car and silver SUV.

Other folders (`3.05.24`, `04.05.2024`, `25.05.2025`, `Я топчик 1`) use the same `FILE...` pattern. Process each folder as its own batch. Check `ffprobe` first in case some clips are not 70mai 1-minute files.

Skip files under 5 MB; they are usually broken or empty. Leave them in place.

## Workflow for one ride

1. Create `D:\70mai\_Edited\ride-XX-<short-name>\edited\` and `\originals\`.
2. Move the ride's clips from `Normal\` and `Event\` into `originals\`. Keep original filenames. Do not copy; do not touch other clips.
3. Scan motion in the new `originals\` folder:
   ```powershell
   python "$env:USERPROFILE\.claude\skills\dashcam-70mai-editor\scripts\motion_scan.py" "D:\70mai\_Edited\ride-06-<short-name>\originals"
   ```
   It prints motion per second and still runs where motion is below 1.5 for 4+ seconds.
4. Choose cuts:
   - Cut runs of 4+ seconds with low motion. Keep 1–2 seconds at each end so the cut is not too sudden.
   - If a clip is parked for most of the minute and drives at the end, keep only the last 13–15 seconds (`trim=47:60`).
   - Drop a clip from the edited video if it is almost still for the whole minute. Keep its original in `originals\`.
   - Keep short 2–3 second stops; at 4x they pass in under a second.
5. Write a plan JSON in `$env:TEMP\ride-06-plan.json`:
   ```json
   {
     "output": "D:/70mai/_Edited/ride-06-<short-name>/edited/ride-06-<short-name>_short-4x-1080p.mp4",
     "speed": 4,
     "crf": 30,
     "clips": [
       {
         "file": "D:/70mai/_Edited/ride-06-<short-name>/originals/FILE...MP4",
         "keep": [[0, 46], [52, 60]]
       }
     ]
   }
   ```
   `keep` is a list of `[start_sec, end_sec]` ranges. Omit it to keep the whole clip. Clips are joined in list order.
6. Run:
   ```powershell
   python "$env:USERPROFILE\.claude\skills\dashcam-70mai-editor\scripts\edit_ride.py" "$env:TEMP\ride-06-plan.json"
   ```
7. Check the output:
   ```powershell
   ffprobe -v error -show_entries format=duration,size,bit_rate:stream=width,height -of default=noprint_wrappers=1 "D:\70mai\_Edited\ride-06-<short-name>\edited\ride-06-<short-name>_short-4x-1080p.mp4"
   ```
   Make a preview sheet in `$env:TEMP` and look at it with the `read` tool:
   ```powershell
   ffmpeg -v error -i "D:\70mai\_Edited\ride-06-<short-name>\edited\ride-06-<short-name>_short-4x-1080p.mp4" -vf "fps=1/5,scale=320:180,tile=4x4" -frames:v 1 -q:v 4 -y "$env:TEMP\ride-06-preview.jpg"
   ```
8. Report duration, size, cuts, and any dropped clip. Then go to the next ride.

## Encoding rules the script handles

- Use `setpts=(PTS-STARTPTS)/speed`. Do not use `setpts=PTS/4` after `trim=47:60`: it leaves an 11.75 s gap and makes the video too long.
- Filter order: `trim` → `setpts` → `crop=1920:1080:0:0` → `fps=30`.
- Mute with `-an`.
- Encode with `-c:v libx264 -preset veryfast -crf 30 -pix_fmt yuv420p -movflags +faststart`.
- Typical output: 5–12 Mbps, about 5–10 times smaller than the originals. Five finished rides: 16 min and 1.9 GB of originals became 3:17 and 213 MB.
- 720p copies are not default. Make them only if Alex asks (`scale=1280:720`).

## Working through the huge archive

- Work in small batches: one ride per plan, 1–6 clips.
- Start with `Normal\` + `Event\` old clips (about 218 clips, 22 GB), then the newer trip folders one at a time.
- Leave `videoReg\` for last and check duplicate names before editing.
- Do not write progress files in `D:\70mai` unless Alex asks. Finished folders in `_Edited\` are the progress list.
- After a batch, report how many rides were done, total edited time and size, and what is left.
- For photos, contact sheets, and people names (Alex, wife, daughter, brothers), use the `photo-video-organizer` skill.
