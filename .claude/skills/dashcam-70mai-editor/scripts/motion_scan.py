import argparse
import os
import re
import subprocess
import sys


WIDTH = 32
HEIGHT = 18


def clip_key(path):
    m = re.search(r'-(\d+)\.mp4$', os.path.basename(path), re.I)
    return (0, int(m.group(1)), path) if m else (1, 0, path)


def collect_files(target):
    if os.path.isfile(target):
        return [target]
    files = []
    for dirpath, _, filenames in os.walk(target):
        for name in filenames:
            if name.lower().endswith('.mp4'):
                files.append(os.path.join(dirpath, name))
    return sorted(files, key=clip_key)


def motion_diff(path):
    out = subprocess.check_output([
        'ffmpeg', '-v', 'error', '-i', path,
        '-vf', f'fps=1,scale={WIDTH}:{HEIGHT}:flags=area,format=gray',
        '-f', 'rawvideo', '-',
    ])
    size = WIDTH * HEIGHT
    frames = [out[i:i + size] for i in range(0, len(out) - size + 1, size)]
    return [
        sum(abs(a - b) for a, b in zip(frames[i], frames[i + 1])) / size
        for i in range(len(frames) - 1)
    ]


def low_runs(values, threshold, min_run):
    runs = []
    start = None
    for i, value in enumerate(values):
        if value < threshold:
            if start is None:
                start = i
        else:
            if start is not None:
                if i - start >= min_run:
                    runs.append((start, i))
                start = None
    if start is not None and len(values) - start >= min_run:
        runs.append((start, len(values)))
    return runs


def main():
    parser = argparse.ArgumentParser(description='Find still parts in dashcam clips.')
    parser.add_argument('path', help='clip file or folder of clips')
    parser.add_argument('--threshold', type=float, default=1.5)
    parser.add_argument('--min-run', type=int, default=4)
    args = parser.parse_args()

    if not os.path.exists(args.path):
        print('Path not found:', args.path, file=sys.stderr)
        raise SystemExit(1)

    files = collect_files(args.path)
    if not files:
        print('No MP4 files found.', file=sys.stderr)
        raise SystemExit(1)

    for path in files:
        try:
            values = motion_diff(path)
        except subprocess.CalledProcessError as exc:
            print(os.path.basename(path), 'ERROR', exc)
            continue
        runs = low_runs(values, args.threshold, args.min_run)
        print(os.path.basename(path), f'({len(values)} s)')
        print('  motion:', ' '.join(f'{v:.1f}' for v in values))
        if runs:
            print('  still runs (trim candidates):', ', '.join(f'[{a}, {b}]' for a, b in runs))
        else:
            print('  still runs (trim candidates): none')


if __name__ == '__main__':
    main()
