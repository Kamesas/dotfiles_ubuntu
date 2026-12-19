---
name: dashcam-70mai-editor
description: Edit 70mai dashcam rides into short 4x 1080p videos — group clips by ride, find stopped parts, cut still time, mute audio. Triggers when Alex asks to edit 70mai/dashcam videos, shorten long car recordings, make memory clips from D:\70mai on the Lenovo, or clean up dashcam footage.
---

# 70mai dashcam editor

Turn long 1-minute dashcam clips into short 4x memory videos with no sound. This came from `D:\70mai` on the Lenovo and `~/photo_video/70mai-oldest/` on the WSL HP.

## What Alex wants

- **4x speed** feels good. He does not want slower or faster by default.
- **No sound** in 4x videos. Fast audio sounds bad. Mute it.
- **1080p** output. Original clips are 1920x1088; crop to 1920x1080.
- **Cut still time**, especially long stops where the picture does not change. Drop a full clip that never moves from the edited video but keep its original.
- Keep clips in correct order. Keep originals untouched and do not delete anything.

## Where things are

- Lenovo: `D:\70mai` over `ssh lenovo` (Windows OpenSSH, `Host lenovo` in `~/.ssh/config`).
- Old folders on Lenovo: `Event`, `Normal`, `videoReg`. `videoReg` has many copies of `Normal` names. `Event` files start with `EMER`. Skip files under 5 MB; they are broken or empty.
- Newer trip folders: `3.05.24`, `04.05.2024`, `25.05.2025`, `Я топчик 1`.
- Work copy on WSL: `~/photo_video/70mai-oldest/` (inside `/mnt/d/PhotoVideo`).
- Copy from Lenovo with:
  ```sh
  scp 'lenovo:D:/70mai/Normal/FILE20190101-000001-002684.MP4' ~/photo_video/70mai-oldest/
  ```
- Wrap PowerShell scripts in UTF-16LE base64 when calling over SSH. Use `[Console]::OutputEncoding=[System.Text.Encoding]::UTF8` so Cyrillic names show.

## Clip names and grouping

70mai names look like `FILE20190101-000001-002684.MP4` or `EMER20190101-000203-002771.MP4`:

- `FILE` or `EMER`
- filename clock: `YYYYMMDD-HHMMSS`
- trailing sequence number: `002684`

The camera clock resets to `2019-01-01 00:00:00` when the card or power resets. The clock time is not the real date. The trailing number goes up across the card, so use it for order.

Group clips into rides:

- Sort by trailing number.
- Consecutive numbers with matching start times are one ride: `00:00:01`, `00:01:03`, `00:02:03`, `00:03:03`, `00:04:04`, `00:05:04`. Each clip is about 60 s.
- A number gap or a time reset means a new ride or a missing part. Do not merge two rides just because their clock times match.
- Name partial rides with `-partial`: for example `ride-01-parking-lot-partial`.
- Keep original filenames inside each ride folder.

Layout:

```
70mai-oldest/
  originals/
    ride-01-parking-lot-partial/
    ride-02-courtyard-to-streets/
    ride-03-yard-drive-partial/
    ride-04-garage-to-streets/
    ride-05-parking-lot-partial/
  edited/
    ride-01-parking-lot-partial_short-4x-1080p.mp4
    ...
```

## Find stopped parts

Run the motion scanner on a ride folder:

```sh
python3 ~/.claude/skills/dashcam-70mai-editor/scripts/motion_scan.py \
  ~/photo_video/70mai-oldest/originals/ride-02-courtyard-to-streets/
```

It prints motion per second and runs where motion is below 1.5 for 4+ seconds. Those are stops, lights, or parked waiting.

Cut rules:

- Remove runs of 4+ seconds with low motion. Keep 1–2 seconds at each end so the cut does not feel too sudden.
- For a clip that is parked for most of the minute and drives at the end, keep only the last 13–15 seconds (for example `trim=47:60`).
- Drop a clip from the edited video if it is almost still for the whole minute. Keep the original file.
- Keep short 2–3 second stops. At 4x they pass in under a second.
- Keep the original order inside each ride and the ride numbers across the folder.

## Edit one ride

Use the edit script. It builds the ffmpeg filter graph, trims, speeds up, crops to 16:9, mutes, and encodes. Put the plan JSON in `/tmp/opencode/`, not in the photo folder.

Plan example:

```json
{
  "output": "/home/alex/photo_video/70mai-oldest/edited/ride-02-courtyard-to-streets_short-4x-1080p.mp4",
  "speed": 4,
  "crf": 30,
  "clips": [
    {
      "file": "/home/alex/photo_video/70mai-oldest/originals/ride-02-courtyard-to-streets/FILE20190101-000001-002684.MP4",
      "keep": [[0, 46], [52, 60]]
    },
    {
      "file": "/home/alex/photo_video/70mai-oldest/originals/ride-02-courtyard-to-streets/FILE20190101-000103-002685.MP4",
      "keep": [[0, 31]]
    }
  ]
}
```

- `keep` is a list of `[start_sec, end_sec]` ranges to keep from that clip, in order.
- If `keep` is omitted, the script keeps the whole clip.
- Every clip in the list is joined in order with hard cuts.

Run:

```sh
python3 ~/.claude/skills/dashcam-70mai-editor/scripts/edit_ride.py /tmp/opencode/ride-02-plan.json
```

Key ffmpeg rules the script handles:

- Use `setpts=(PTS-STARTPTS)/speed`. Do not use `setpts=PTS/4` after `trim=47:60`: it leaves a 11.75 s gap and makes the video too long.
- `trim=start:end` keeps the original start time; subtract `STARTPTS` before dividing by speed.
- Order: `trim` → `setpts` → `crop=1920:1080:0:0` → `fps=30`.
- Mute with `-an`. Encode with `-c:v libx264 -preset veryfast -crf 30 -pix_fmt yuv420p -movflags +faststart`.

Typical results: 5–12 Mbps, roughly 5–10 times smaller than the originals. Example: 16 clips (1.9 GB, about 16 min) became 5 videos (3:17, 213 MB). If Alex asks for smaller files later, make 720p copies with `scale=1280:720`; keep 1080p as the default.

## Check and report

- Check each output:
  ```sh
  ffprobe -v error -show_entries format=duration,size,bit_rate:stream=width,height -of default=noprint_wrappers=1 output.mp4
  ```
- Make a quick preview sheet and look at it with the `read` tool:
  ```sh
  ffmpeg -v error -i output.mp4 -vf "fps=1/5,scale=320:180,tile=4x4" \
    -frames:v 1 -q:v 4 -y /tmp/opencode/preview.jpg
  ```
- Report each ride: duration, size, which parts were cut, and any clip dropped from the edited version.
- Mention total size saved. Tell Alex the originals are still in `originals/`.

## Tools

- `ffmpeg` and `ffprobe` are in `~/.local/bin`, linked to `~/.local/opt/ffmpeg`.
- If missing, see `photo-video-organizer` skill for the static download steps.
- For photo/video cleanup, contact sheets, and people names (Alex, wife, daughter, brothers), use `photo-video-organizer`.
