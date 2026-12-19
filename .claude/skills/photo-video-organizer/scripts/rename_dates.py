import os
import re
import sys


def convert(name):
    def dash(m):
        y, mo, d = m.groups()
        return f'{d}.{mo}.{y}'

    def compact(m):
        y, mo, d = m.groups()
        return f'{d}.{mo}.{y}'

    new = re.sub(r'(?<!\d)(20\d{2})-(\d{2})-(\d{2})(?!\d)', dash, name)
    new = re.sub(r'(?<!\d)(20\d{2})(\d{2})(\d{2})(?=_)', compact, new)
    return new


def main():
    if len(sys.argv) != 2:
        raise SystemExit('usage: rename_dates.py <folder>')
    root = os.path.abspath(sys.argv[1])

    paths = []
    for dirpath, dirnames, filenames in os.walk(root):
        for f in filenames:
            paths.append(os.path.join(dirpath, f))
        for d in dirnames:
            paths.append(os.path.join(dirpath, d))

    paths.sort(key=lambda p: p.count(os.sep), reverse=True)
    changed = 0
    skipped = 0
    for p in paths:
        base = os.path.basename(p)
        new_base = convert(base)
        if new_base == base:
            continue
        new_p = os.path.join(os.path.dirname(p), new_base)
        if os.path.exists(new_p):
            print('EXISTS, skip:', new_p)
            skipped += 1
            continue
        os.rename(p, new_p)
        changed += 1

    print('renamed:', changed, 'skipped:', skipped)


if __name__ == '__main__':
    main()
