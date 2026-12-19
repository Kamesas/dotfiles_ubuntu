import json
import os
import subprocess
import sys


def sec(value):
    return f'{float(value):g}'


def build_filter(clips, speed):
    chains = []
    segments = []

    for ci, clip in enumerate(clips):
        ranges = clip.get('keep') or []
        if not ranges:
            label = f'seg{len(segments)}'
            chains.append(
                f'[{ci}:v]setpts=(PTS-STARTPTS)/{sec(speed)},'
                f'crop=1920:1080:0:0,fps=30[{label}]'
            )
            segments.append(label)
            continue

        if len(ranges) == 1:
            s, e = ranges[0]
            label = f'seg{len(segments)}'
            chains.append(
                f'[{ci}:v]trim=start={sec(s)}:end={sec(e)},'
                f'setpts=(PTS-STARTPTS)/{sec(speed)},'
                f'crop=1920:1080:0:0,fps=30[{label}]'
            )
            segments.append(label)
            continue

        parts = [f'split_{ci}_{j}' for j in range(len(ranges))]
        chains.append(
            f'[{ci}:v]split={len(ranges)}' + ''.join(f'[{p}]' for p in parts)
        )
        for j, (s, e) in enumerate(ranges):
            label = f'seg{len(segments)}'
            chains.append(
                f'[{parts[j]}]trim=start={sec(s)}:end={sec(e)},'
                f'setpts=(PTS-STARTPTS)/{sec(speed)},'
                f'crop=1920:1080:0:0,fps=30[{label}]'
            )
            segments.append(label)

    joined = ''.join(f'[{seg}]' for seg in segments)
    chains.append(f'{joined}concat=n={len(segments)}:v=1:a=0[v]')
    return ';'.join(chains)


def main():
    if len(sys.argv) != 2:
        print('usage: edit_ride.py plan.json', file=sys.stderr)
        raise SystemExit(2)

    with open(sys.argv[1]) as fh:
        plan = json.load(fh)

    clips = plan.get('clips') or []
    if not clips:
        print('Plan has no clips.', file=sys.stderr)
        raise SystemExit(1)

    output = plan.get('output')
    if not output:
        print('Plan has no output path.', file=sys.stderr)
        raise SystemExit(1)

    speed = plan.get('speed', 4)
    crf = plan.get('crf', 30)
    preset = plan.get('preset', 'veryfast')

    if speed <= 0:
        print('speed must be above 0.', file=sys.stderr)
        raise SystemExit(1)

    inputs = []
    for clip in clips:
        path = clip.get('file')
        if not path or not os.path.isfile(path):
            print('Missing clip:', path, file=sys.stderr)
            raise SystemExit(1)
        ranges = clip.get('keep') or []
        for pair in ranges:
            if len(pair) != 2 or float(pair[0]) < 0 or float(pair[1]) <= float(pair[0]):
                print('Bad keep range:', pair, 'in', path, file=sys.stderr)
                raise SystemExit(1)
        inputs.append(path)

    os.makedirs(os.path.dirname(os.path.abspath(output)), exist_ok=True)
    filter_complex = build_filter(clips, speed)

    cmd = ['ffmpeg', '-v', 'error', '-stats', '-y']
    for path in inputs:
        cmd += ['-i', path]
    cmd += [
        '-filter_complex', filter_complex,
        '-map', '[v]', '-an',
        '-c:v', 'libx264', '-preset', preset, '-crf', str(crf),
        '-pix_fmt', 'yuv420p', '-movflags', '+faststart',
        output,
    ]

    subprocess.run(cmd, check=True)

    duration = subprocess.check_output([
        'ffprobe', '-v', 'error', '-show_entries', 'format=duration',
        '-of', 'default=noprint_wrappers=1:nokey=1', output,
    ]).decode().strip()
    size_mb = os.path.getsize(output) / (1024 * 1024)
    print(f'Done: {output}')
    print(f'Duration: {float(duration):.1f} s, size: {size_mb:.1f} MB')


if __name__ == '__main__':
    main()
