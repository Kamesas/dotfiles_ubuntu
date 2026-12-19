import argparse
import os
import re
import sys
from datetime import datetime


NAME_RE = re.compile(r'^(FILE|EMER)(\d{8})-(\d{6})-(\d+)\.mp4$', re.I)
DEFAULT_DIRS = [r'D:\70mai\Normal', r'D:\70mai\Event']


def collect(folders):
    clips = []
    skipped = 0
    for folder in folders:
        if not os.path.isdir(folder):
            print('Folder not found:', folder, file=sys.stderr)
            continue
        for dirpath, _, filenames in os.walk(folder):
            for name in filenames:
                if not name.lower().endswith('.mp4'):
                    continue
                m = NAME_RE.match(name)
                if not m:
                    skipped += 1
                    continue
                try:
                    dt = datetime.strptime(m.group(2) + m.group(3), '%Y%m%d%H%M%S')
                except ValueError:
                    skipped += 1
                    continue
                path = os.path.join(dirpath, name)
                clips.append({
                    'name': name,
                    'folder': os.path.basename(dirpath),
                    'seq': int(m.group(4)),
                    'dt': dt,
                    'size': os.path.getsize(path) if os.path.isfile(path) else 0,
                })
    return clips, skipped


def is_same_ride(prev, clip, max_step):
    gap = clip['seq'] - prev['seq']
    delta = (clip['dt'] - prev['dt']).total_seconds()
    return gap <= 1 and 0 <= delta <= max_step


def group_clips(clips, max_step):
    clips = sorted(clips, key=lambda c: (c['seq'], c['dt'], c['name']))
    groups = []
    for clip in clips:
        if groups and is_same_ride(groups[-1][-1], clip, max_step):
            groups[-1].append(clip)
        else:
            groups.append([clip])

    result = []
    for i, group in enumerate(groups):
        if i == 0:
            why = 'start'
        else:
            prev = groups[i - 1][-1]
            first = group[0]
            gap = first['seq'] - prev['seq']
            delta = (first['dt'] - prev['dt']).total_seconds()
            if gap > 1:
                why = f'seq gap {prev["seq"]}->{first["seq"]}'
            elif delta < 0:
                why = f'time went back {prev["dt"].strftime("%H:%M:%S")}->{first["dt"].strftime("%H:%M:%S")}'
            else:
                why = f'time jump {prev["dt"].strftime("%H:%M:%S")}->{first["dt"].strftime("%H:%M:%S")}'
        result.append((group, why))
    return result


def main():
    parser = argparse.ArgumentParser(description='List 70mai clips sorted by sequence and suggest ride groups.')
    parser.add_argument('folders', nargs='*', default=DEFAULT_DIRS)
    parser.add_argument('--max-step', type=int, default=150,
                        help='max seconds between clip starts to stay in one ride (default 150)')
    args = parser.parse_args()

    folders = [os.path.expandvars(os.path.expanduser(f)) for f in args.folders]
    if not any(os.path.isdir(f) for f in folders):
        print('No folders found:', ', '.join(folders), file=sys.stderr)
        raise SystemExit(1)

    clips, skipped = collect(folders)
    if not clips:
        print('No 70mai named MP4 files found.', file=sys.stderr)
        raise SystemExit(1)

    groups = group_clips(clips, args.max_step)
    print(f'Clips: {len(clips)} in {len(groups)} candidate ride(s), skipped non-70mai: {skipped}')
    for i, (group, why) in enumerate(groups, 1):
        total_mb = sum(c['size'] for c in group) / (1024 * 1024)
        first = group[0]
        last = group[-1]
        print()
        print(f'Group {i:02d}: seq {first["seq"]}..{last["seq"]}, {len(group)} clip(s), '
              f'{total_mb:.0f} MB, {first["dt"].strftime("%Y-%m-%d %H:%M:%S")} '
              f'(start reason: {why})')
        for c in group:
            print(f'  {c["seq"]:6d}  {c["folder"]}\\{c["name"]}  {c["size"] / (1024 * 1024):.1f} MB')


if __name__ == '__main__':
    main()
