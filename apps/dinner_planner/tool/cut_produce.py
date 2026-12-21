"""Cut one picture of several ingredients into a picture of each.

The pictures on the shopping list start as a "sheet": one image with a
transparent background and a row of things with clear space between them,
left to right. This cuts the sheet at the gaps and writes, for each thing:

    assets/produce/<id>.webp         the whole thing, opened by a tap
    assets/produce/<id>.thumb.webp   the small picture on the list

then rewrites lib/data/pictures.dart from what is in that folder.

    python tool/cut_produce.py SHEET.png parsley+,cilantro+,thyme+,chives+
    python tool/cut_produce.py SHEET.png garlic,shallot --contact preview.png
    python tool/cut_produce.py --index        # only rewrite pictures.dart

Each name is the ingredient's id in the recipes. A "+" after it crops the
small picture to the most detailed part: right for leaves, where the leaf
shape is what tells two bunches apart and the whole bunch shrunk to a
thumbnail is a green blob. Leave it off for anything known by its outline
(an onion, a pepper), which a crop would cut off.

The sheet itself is not kept in the repository; the cut pictures are.
Needs Pillow and numpy.
"""

import argparse
import os
import sys

APP = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(APP, 'assets', 'produce')
INDEX = os.path.join(APP, 'lib', 'data', 'pictures.dart')

WHOLE = 640  # longest side of the picture a tap opens
THUMB = 144  # the list shows it at 44 logical pixels; this covers a 3x screen

# Around each thing a generated sheet leaves a haze: alpha under about 24,
# with junk color. The thing itself sits at 230 and up.
HAZE, SOLID = 28.0, 228.0


def write_index():
    ids = sorted(f[: -len('.thumb.webp')] for f in os.listdir(OUT) if f.endswith('.thumb.webp'))
    for i in ids:
        assert os.path.exists(os.path.join(OUT, f'{i}.webp')), f'{i} has a small picture and no whole one'
    lines = [
        '// Written by tool/cut_produce.py from the files in assets/produce.',
        '// Do not edit: run that script.',
        '',
        '/// The ingredients there is a picture of.',
        'const Set<String> pictured = {',
        *[f"  '{i}'," for i in ids],
        '};',
        '',
    ]
    with open(INDEX, 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(lines))
    print(f'{len(ids)} pictures listed in lib/data/pictures.dart')


def best_square(detail, side):
    """Top-left corner of the side x side window holding the most detail."""
    import numpy as np

    s = np.pad(detail.cumsum(0).cumsum(1), ((1, 0), (1, 0)))
    win = s[side:, side:] - s[:-side, side:] - s[side:, :-side] + s[:-side, :-side]
    y, x = np.unravel_index(np.argmax(win), win.shape)
    return int(x), int(y)


def cut(sheet, names, contact):
    import numpy as np
    from PIL import Image

    a = np.array(Image.open(sheet).convert('RGBA')).astype(np.float32)
    alpha = np.clip((a[..., 3] - HAZE) / (SOLID - HAZE), 0, 1)
    a[..., 3] = alpha * 255
    clean = Image.fromarray(a.astype(np.uint8), 'RGBA')

    solid = alpha > 0.15
    runs, start = [], None
    for x, filled in enumerate(solid.any(axis=0)):
        if filled and start is None:
            start = x
        if not filled and start is not None:
            runs.append((start, x))
            start = None
    if start is not None:
        runs.append((start, solid.shape[1]))
    runs = [r for r in runs if r[1] - r[0] > 40]
    if len(runs) != len(names):
        sys.exit(f'The sheet has {len(runs)} things with clear space between them, and {len(names)} names were given.')

    lum = (0.299 * a[..., 0] + 0.587 * a[..., 1] + 0.114 * a[..., 2]) * alpha
    gy, gx = np.gradient(lum)
    detail = np.hypot(gx, gy) * alpha

    os.makedirs(OUT, exist_ok=True)
    shown = []
    for (x0, x1), name in zip(runs, names):
        crop = name.endswith('+')
        name = name.rstrip('+')
        ys = np.where(solid[:, x0:x1].any(axis=1))[0]
        y0, y1 = int(ys.min()), int(ys.max()) + 1
        whole = clean.crop((x0, y0, x1, y1))
        w, h = whole.size

        big = whole.copy()
        big.thumbnail((WHOLE, WHOLE), Image.LANCZOS)
        big.save(os.path.join(OUT, f'{name}.webp'), 'WEBP', quality=82, method=6)

        if crop:
            side = min(w, h, int(0.5 * max(w, h)))
            cx, cy = best_square(detail[y0:y1, x0:x1], side)
            small = whole.crop((cx, cy, cx + side, cy + side)).resize((THUMB, THUMB), Image.LANCZOS)
        else:
            fitted = whole.copy()
            fitted.thumbnail((THUMB, THUMB), Image.LANCZOS)
            small = Image.new('RGBA', (THUMB, THUMB), (0, 0, 0, 0))
            small.paste(fitted, ((THUMB - fitted.width) // 2, (THUMB - fitted.height) // 2))
        small.save(os.path.join(OUT, f'{name}.thumb.webp'), 'WEBP', quality=80, method=6)

        kb = [os.path.getsize(os.path.join(OUT, f)) / 1024 for f in (f'{name}.webp', f'{name}.thumb.webp')]
        print(f'{name}: {w}x{h}{", cropped" if crop else ""}; {kb[0]:.0f} KB + {kb[1]:.1f} KB')
        shown.append((name, big, small))

    if contact:
        light, dark, tile = (255, 246, 243), (26, 18, 16), 126
        page = Image.new('RGB', (40 + (tile + 20) * 2 + 320, 20 + 300 * len(shown)), (245, 240, 236))
        for i, (name, big, small) in enumerate(shown):
            y = 20 + 300 * i
            for j, ground in enumerate((light, dark)):
                t = Image.new('RGBA', (tile, tile), ground + (255,))
                t.alpha_composite(small.resize((tile, tile), Image.LANCZOS))
                page.paste(t.convert('RGB'), (20 + (tile + 20) * j, y))
            b = Image.new('RGBA', big.size, light + (255,))
            b.alpha_composite(big)
            b.thumbnail((280, 280), Image.LANCZOS)
            page.paste(b.convert('RGB'), (40 + (tile + 20) * 2, y))
        page.save(contact)
        print('preview:', contact)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('sheet', nargs='?')
    p.add_argument('names', nargs='?', help='ids left to right, comma separated; "+" after one crops its small picture')
    p.add_argument('--contact', help='also write a preview image here')
    p.add_argument('--index', action='store_true', help='only rewrite lib/data/pictures.dart')
    args = p.parse_args()
    if not args.index:
        if not args.sheet or not args.names:
            p.error('give a sheet and the names on it, or --index')
        cut(args.sheet, [n.strip() for n in args.names.split(',') if n.strip()], args.contact)
    write_index()


if __name__ == '__main__':
    main()
