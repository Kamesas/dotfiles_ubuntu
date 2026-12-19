import json
import os
import subprocess
import sys


def sec(value):
    return f'{float(value):g}'


def has_audio(path):
    out = subprocess.check_output([
        'ffprobe', '-v', 'error', '-select_streams', 'a',
        '-show_entries', 'stream=index', '-of', 'csv=p=0', path,
    ])
    return bool(out.strip())


def build_filter(clips, speed, with_audio):
    chains = []
    video_labels = []
    audio_labels = []

    for ci, clip in enumerate(clips):
        ranges = clip.get('keep') or []

        if not ranges:
            vlabel = f'v{len(video_labels)}'
            chains.append(
                f'[{ci}:v]setpts=(PTS-STARTPTS)/{sec(speed)},'
                f'crop=1920:1080:0:0,fps=30[{vlabel}]'
            )
            video_labels.append(vlabel)
            if with_audio:
                alabel = f'a{len(audio_labels)}'
                chains.append(f'[{ci}:a]asetpts=PTS-STARTPTS[{alabel}]')
                audio_labels.append(alabel)
            continue

        count = len(ranges)
        if count == 1:
            v_sources = [f'{ci}:v']
            a_sources = [f'{ci}:a'] if with_audio else []
        else:
            v_parts = [f'vsplit_{ci}_{j}' for j in range(count)]
            chains.append(
                f'[{ci}:v]split={count}' + ''.join(f'[{p}]' for p in v_parts)
            )
            v_sources = v_parts
            if with_audio:
                a_parts = [f'asplit_{ci}_{j}' for j in range(count)]
                chains.append(
                    f'[{ci}:a]asplit={count}' + ''.join(f'[{p}]' for p in a_parts)
                )
                a_sources = a_parts
            else:
                a_sources = []

        for j, (s, e) in enumerate(ranges):
            vlabel = f'v{len(video_labels)}'
            chains.append(
                f'[{v_sources[j]}]trim=start={sec(s)}:end={sec(e)},'
                f'setpts=(PTS-STARTPTS)/{sec(speed)},'
                f'crop=1920:1080:0:0,fps=30[{vlabel}]'
            )
            video_labels.append(vlabel)
            if with_audio:
                alabel = f'a{len(audio_labels)}'
                chains.append(
                    f'[{a_sources[j]}]atrim=start={sec(s)}:end={sec(e)},'
                    f'asetpts=PTS-STARTPTS[{alabel}]'
                )
                audio_labels.append(alabel)

    if with_audio:
        joined = ''.join(
            f'[{v}][{a}]' for v, a in zip(video_labels, audio_labels)
        )
        chains.append(
            f'{joined}concat=n={len(video_labels)}:v=1:a=1[v][a]'
        )
    else:
        joined = ''.join(f'[{v}]' for v in video_labels)
        chains.append(f'{joined}concat=n={len(video_labels)}:v=1:a=0[v]')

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

    speed = float(plan.get('speed', 4))
    crf = plan.get('crf', 30)
    preset = plan.get('preset', 'veryfast')
    with_audio = bool(plan.get('audio', False))

    if speed <= 0:
        print('speed must be above 0.', file=sys.stderr)
        raise SystemExit(1)
    if with_audio and speed != 1:
        print('audio: true only works with speed: 1.', file=sys.stderr)
        raise SystemExit(1)

    inputs = []
    for clip in clips:
        path = clip.get('file')
        if not path or not os.path.isfile(path):
            print('Missing clip:', path, file=sys.stderr)
            raise SystemExit(1)
        if with_audio and not has_audio(path):
            print('Clip has no audio stream:', path, file=sys.stderr)
            raise SystemExit(1)
        ranges = clip.get('keep') or []
        for pair in ranges:
            if len(pair) != 2 or float(pair[0]) < 0 or float(pair[1]) <= float(pair[0]):
                print('Bad keep range:', pair, 'in', path, file=sys.stderr)
                raise SystemExit(1)
        inputs.append(path)

    os.makedirs(os.path.dirname(os.path.abspath(output)), exist_ok=True)
    filter_complex = build_filter(clips, speed, with_audio)

    cmd = ['ffmpeg', '-v', 'error', '-stats', '-y']
    for path in inputs:
        cmd += ['-i', path]
    cmd += ['-filter_complex', filter_complex, '-map', '[v]']
    if with_audio:
        cmd += ['-map', '[a]', '-c:a', 'aac', '-b:a', '128k']
    else:
        cmd += ['-an']
    cmd += [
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
