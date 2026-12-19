---
name: dashcam-70mai-editor
description: Edit 70mai dashcam videos on the Lenovo — make 4x muted 1080p ride videos from old Normal/Event clips, or join newer 2025 trips at normal speed with sound. Handles grouping, cutting stops, and saving each ride in D:\70mai\_Edited with its originals. Triggers when Alex asks to edit 70mai/dashcam videos, shorten car recordings, make memory clips from D:\70mai, or organize dashcam trips.
---

# 70mai dashcam editor (Lenovo folder)

Work directly in `D:\70mai` on the Lenovo Windows PC. Do not copy the archive to another machine. It is large: about 65 GB and 600+ clips. Process one ride or trip at a time and report after each batch.

## What Alex wants

- **Old loop rides** (`Normal\` + `Event\`): 4x speed, muted, 1080p, cut still time, one short video per ride. 4x feels good to him; do not change it.
- **Newer 2025 trip folders**: look at each trip first, then choose:
  - **Short or interesting trip** → normal speed with sound, one joined video, name `_real-1x-1080p.mp4`.
  - **Long or repetitive trip** → 4x muted, name `_short-4x-1080p.mp4`.
- Cut long stops and broken parts in both styles.
- **1080p** output. Original clips are 1920x1088; crop to 1920x1080.
- Keep clips in correct order.
- Keep originals untouched. **Never delete** raw clips, broken clips, duplicates, or other files. Move only the clips for the ride/trip being processed.

## Folders on the Lenovo

Top level of `D:\70mai`:

```text
_Edited\        finished rides and trips, one folder each
Normal\         old main loop clips (FILE...), about 175 clips, 17.3 GB
Event\          old emergency clips (EMER...), about 43 clips, 4.5 GB
videoReg\       older copy set, about 97 files, 10.5 GB
3.05.24\        newer trips, 84 clips total, all 2025-05-03
04.05.2024\     newer trip, 21 clips, files are 2025-05-04 (folder year is wrong)
25.05.2025\     newer trips over 5 dates, 151 clips
Я топчик 1\     newer trip, 13 clips, 2025-05-25 12:36–12:51
video_2025-05-02_*.mp4   three small loose files (5–9 MB)
```

Details of the newer folders:

- `Я топчик 1\` has 13 clips in one continuous drive, with one ~4 min unrecorded gap. Good first test for normal speed with sound.
- `3.05.24\` contains `Normal\` (49 clips) and inside it `to\` (16 clips) and `from\` (19 clips). Your wife already split some of this day by hand. Check times and frames before deciding the groups.
- `04.05.2024\` has 21 clips from 2025-05-04, 12:05–12:38. Use `2025-05-04-...` in the folder name, not 2024.
- `25.05.2025\` has 5 separate days: May 16 (16 clips), May 18 (122 clips), May 21 (2), May 23 (1), May 25 (10). Split by date, and split May 18 further by time gaps.
- `video_2025-05-02_*.mp4` are small files. Check them with `ffprobe` and frames before treating them as dashcam clips.

### `_Edited` layout

Old rides:

```text
D:\70mai\_Edited\ride-06-<short-name>\
  edited\
    ride-06-<short-name>_short-4x-1080p.mp4
  originals\
    FILE...MP4  (and EMER...MP4 if the ride has an event clip)
```

Dated 2025 trips sit next to the rides:

```text
D:\70mai\_Edited\2025-05-25-ya-topchik-1\
  edited\
    2025-05-25-ya-topchik-1_real-1x-1080p.mp4
  originals\
    FILE...MP4
```

Already done: `ride-01-parking-lot-partial` to `ride-05-parking-lot-partial` (16 originals, 5 edited videos).

`Event\` clips are **not** only extras. They often fill missing minutes of the same ride as `Normal\` clips. Always group `Normal` and `Event` together by trailing sequence number.

`videoReg\` has 91 files with the same names as `Normal\`. Treat them as copies. Leave `videoReg` until the end, then compare names and hashes before editing anything there. Do not edit the same clip twice.

### Tools on the Lenovo

- Python 3.12: use `python` (not `python3`; `python3` may be the Windows Store alias).
- `ffmpeg`, `ffprobe` and PowerShell are installed and in PATH.
- Scripts live in `$env:USERPROFILE\.claude\skills\dashcam-70mai-editor\scripts\`.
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
   For another folder, pass its path:
   ```powershell
   python "$env:USERPROFILE\.claude\skills\dashcam-70mai-editor\scripts\index_rides.py" "D:\70mai\Я топчик 1"
   ```
   It lists clips sorted by sequence number and prints candidate groups with reasons for breaks. It searches subfolders too.
2. One ride = clips in sequence order where the next start time is about 60 s to 2.5 min after the previous start. Event clips can be longer than 60 s.
3. Start a new ride when the sequence number has a gap, the date changes, the time jumps by more than about 2.5 min, or the time goes back (for example to `00:00:01`).
4. Use `--max-step SECONDS` to change the split threshold. Example: `Я топчик 1` shows two groups at the default 150 s because of its 4 min gap; pass `--max-step 300` or treat it as one trip after checking frames.
5. A sequence gap or missing clip makes a partial ride. Add `-partial` to the name, for example `ride-06-parking-lot-partial`.
6. Some remaining old clips may continue a finished ride. Check the first sequence number and time against the last clip in that ride's `originals\`. If it continues directly, tell Alex before deciding whether to extend the old ride or start a new one.
7. Look at frames before naming a ride or trip. Use the `photo-video-organizer` skill for contact sheets and family names. Alex's two brothers appear at the start of ride-02: two men near the blue car and silver SUV.
8. Skip files under 5 MB; they are usually broken or empty. Leave them in place.

## Workflow for one ride or trip

1. Create the folder in `D:\70mai\_Edited\` with `edited\` and `originals\`:
   - old ride: `ride-XX-<short-name>\`
   - 2025 trip: `YYYY-MM-DD-<short-name>\` (real date first)
2. Move the clips for that ride/trip from the raw folder into `originals\`. Keep original filenames. Do not copy; do not touch other clips.
3. Scan motion in `originals\`:
   ```powershell
   python "$env:USERPROFILE\.claude\skills\dashcam-70mai-editor\scripts\motion_scan.py" "D:\70mai\_Edited\2025-05-25-ya-topchik-1\originals"
   ```
   It prints motion per second and still runs where motion is below 1.5 for 4+ seconds.
4. Choose cuts:
   - **4x muted style:** cut runs of 4+ seconds with low motion. Keep 1–2 seconds at each end. For a clip parked most of the minute and driving at the end, keep only the last 13–15 seconds (`trim=47:60`). Drop a nearly still clip from the edited video but keep its original. Keep short 2–3 s stops.
   - **1x with sound style:** keep the normal flow of the trip, including traffic lights and short stops. Cut only long still waits (about 30+ seconds with no moving picture) and broken/empty pieces. Join clips in sequence order; unrecorded gaps become clean jump cuts automatically.
5. Write a plan JSON in `$env:TEMP\ride-plan.json`.

   4x muted plan:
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

   1x with sound plan:
   ```json
   {
     "output": "D:/70mai/_Edited/2025-05-25-ya-topchik-1/edited/2025-05-25-ya-topchik-1_real-1x-1080p.mp4",
     "speed": 1,
     "audio": true,
     "crf": 28,
     "clips": [
       {"file": "D:/70mai/_Edited/2025-05-25-ya-topchik-1/originals/FILE...343.MP4"},
       {"file": "D:/70mai/_Edited/2025-05-25-ya-topchik-1/originals/FILE...344.MP4"}
     ]
   }
   ```

   - `keep` is a list of `[start_sec, end_sec]` ranges. Omit it to keep the whole clip. Clips are joined in list order.
   - `audio: true` only works with `speed: 1`. The script checks that each clip has an audio stream.
6. Run:
   ```powershell
   python "$env:USERPROFILE\.claude\skills\dashcam-70mai-editor\scripts\edit_ride.py" "$env:TEMP\ride-plan.json"
   ```
7. Check the output:
   ```powershell
   ffprobe -v error -show_entries format=duration,size,bit_rate:stream=width,height,codec_type,codec_name -of default=noprint_wrappers=1 "D:\70mai\_Edited\2025-05-25-ya-topchik-1\edited\2025-05-25-ya-topchik-1_real-1x-1080p.mp4"
   ```
   Make a preview sheet in `$env:TEMP` and look at it with the `read` tool:
   ```powershell
   ffmpeg -v error -i "D:\70mai\_Edited\2025-05-25-ya-topchik-1\edited\2025-05-25-ya-topchik-1_real-1x-1080p.mp4" -vf "fps=1/30,scale=320:180,tile=4x4" -frames:v 1 -q:v 4 -y "$env:TEMP\trip-preview.jpg"
   ```
8. Report duration, size, style (1x sound or 4x muted), cuts, and any dropped clip. Then go to the next ride/trip.

## Encoding rules the script handles

- Use `setpts=(PTS-STARTPTS)/speed`. Do not use `setpts=PTS/4` after `trim=47:60`: it leaves an 11.75 s gap and makes the video too long.
- Filter order: `trim` → `setpts` → `crop=1920:1080:0:0` → `fps=30`.
- Muted style: `-an`. Audio style: AAC `-c:a aac -b:a 128k` (supported only with `speed: 1`).
- Video: `-c:v libx264 -preset veryfast -pix_fmt yuv420p -movflags +faststart`, CRF 30 for 4x and start with CRF 28 for 1x; if a 1x file is too big, try CRF 30 before going to 720p.
- Four old 4x rides and one short partial: 16 min and 1.9 GB of originals became 3:17 and 213 MB (5–12 Mbps).
- 720p copies are not default. Make them only if Alex asks (`scale=1280:720`).

## Working through the huge archive

- Work in small batches: one ride or trip per plan. Check frames before deciding style or cuts.
- First finish the old `Normal\` + `Event\` clips (about 218 clips, 49 candidate groups), numbering `ride-06` onward.
- Then newer folders:
  1. `Я топчик 1\` — first test as one `2025-05-25-ya-topchik-1` real-speed-with-sound video.
  2. `3.05.24\` — split into `2025-05-03-*` trips using `to\`, `from\`, and the 49 top-level clips.
  3. `04.05.2024\` — rename to real date `2025-05-04-*`; split at the big gaps.
  4. `25.05.2025\` — split by day and then by time gaps; do not make one 2-hour video unless Alex asks.
  5. Loose `video_2025-05-02_*.mp4` — inspect separately.
  6. `videoReg\` last — check duplicate names/hashes before editing.
- Do not write progress files in `D:\70mai` unless Alex asks. Finished folders in `_Edited\` are the progress list.
- After a batch, report how many rides/trips were done, edited time and size, and what is left.
- For photos, contact sheets, and people names (Alex, wife, daughter, brothers), use the `photo-video-organizer` skill.
