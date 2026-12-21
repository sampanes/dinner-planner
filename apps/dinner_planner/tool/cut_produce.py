"""Cut one picture of several ingredients into a picture of each.

The pictures on the shopping list start as a "sheet": one image with a
transparent background and a row of things, left to right. This cuts the
sheet into its things and writes, for each one:

    assets/produce/<id>.webp         the whole thing, opened by a tap
    assets/produce/<id>.thumb.webp   the small picture on the list

then rewrites lib/data/pictures.dart from what is in that folder.

    python tool/cut_produce.py SHEET.png parsley+,cilantro+,thyme+,chives+
    python tool/cut_produce.py SHEET.png garlic,shallot --contact preview.png
    python tool/cut_produce.py --index        # only rewrite pictures.dart
    python tool/cut_produce.py SHEET.png produce,bakery,deli,meat --sections

Each name is the ingredient's id in the recipes. A "+" after it crops the
small picture to the most detailed part: right for leaves, where the leaf
shape is what tells two bunches apart and the whole bunch shrunk to a
thumbnail is a green blob. Leave it off for anything known by its outline
(an onion, a pepper), which a crop would cut off.

Where the sheet has clear space from top to bottom between its things, it
is cut there. Where it does not (two things lying at a slant, one above the
edge of the other, or two leaves touching), the things are told apart by
shape instead, and each picture shows only its own thing. Always look at
the preview: a cut through the wrong place is easy to see and the script
cannot tell.

With --sections the names are the list's sections (the keys of `sections`
in lib/core/store_order.dart), and each thing is written once, small, as
assets/sections/<key>.webp: the picture beside a section's heading.

The sheet itself is not kept in the repository; the cut pictures are.
Needs Pillow and numpy, and scipy for a sheet with no clear space.
"""

import argparse
import os
import sys

APP = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(APP, 'assets', 'produce')
SECTIONS = os.path.join(APP, 'assets', 'sections')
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


def by_columns(solid, count):
    """Which thing each pixel belongs to, where clear columns part them.

    Things are numbered from 1, left to right; -1 is a speck to leave out.
    None when the clear columns do not make `count` things.
    """
    import numpy as np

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
    if len(runs) != count:
        return None
    owner = np.where(solid, -1, 0)
    for i, (x0, x1) in enumerate(runs):
        owner[:, x0:x1][solid[:, x0:x1]] = i + 1
    return owner


def by_shape(solid, count):
    """The same, for a sheet whose things overlap side to side or touch.

    Each piece of the sheet that hangs together is a thing. Too few pieces
    means two things touch: the sheet is worn away from its edges until the
    thin places break, and every pixel then goes to the nearest of what is
    left. Too many means one thing is in pieces (two potatoes): the two
    nearest pieces are joined until the number is right.
    """
    import numpy as np
    from scipy import ndimage

    eight = np.ones((3, 3), bool)

    def big(mask):
        lab, n = ndimage.label(mask, structure=eight)
        if n == 0:
            return lab, []
        sizes = ndimage.sum(mask, lab, range(1, n + 1))
        return lab, [i + 1 for i, s in enumerate(sizes) if s > 0.03 * sizes.max()]

    lab, keep = big(solid)
    seeds = lab
    worn = 0
    while len(keep) < count and worn < 60:
        worn += 3
        seeds, keep = big(ndimage.binary_erosion(solid, structure=eight, iterations=worn))
    if len(keep) < count:
        return None

    groups = [[k] for k in keep]
    if len(groups) > count:
        far = {k: ndimage.distance_transform_edt(seeds != k) for k in keep}
        while len(groups) > count:
            gap, pair = min(
                (min(far[a][seeds == b].min() for a in groups[i] for b in groups[j]), (i, j))
                for i in range(len(groups))
                for j in range(i + 1, len(groups))
            )
            i, j = pair
            groups[i] += groups.pop(j)

    def middle(group):
        return float(np.mean(np.where(np.isin(seeds, group))[1]))

    groups.sort(key=middle)
    seed = np.zeros(solid.shape, int)
    for i, group in enumerate(groups):
        seed[np.isin(seeds, group)] = i + 1

    away, (ny, nx) = ndimage.distance_transform_edt(seed == 0, return_indices=True)
    owner = np.where(solid, seed[ny, nx], 0)
    # A piece with no seed in it is a speck: kept only when it sits against
    # a thing (a stem the wearing away cut off), dropped when it floats.
    pieces, n = ndimage.label(solid, structure=eight)
    if n:
        index = range(1, n + 1)
        seeded = ndimage.maximum(seed, pieces, index)
        near = ndimage.minimum(away, pieces, index)
        for p, (s, d) in enumerate(zip(seeded, near)):
            if s == 0 and d > 12:
                owner[pieces == p + 1] = -1
    return owner


def cut(sheet, names, contact, sections=False):
    import numpy as np
    from PIL import Image

    a = np.array(Image.open(sheet).convert('RGBA')).astype(np.float32)
    alpha = np.clip((a[..., 3] - HAZE) / (SOLID - HAZE), 0, 1)
    a[..., 3] = alpha * 255

    solid = alpha > 0.15
    owner = by_columns(solid, len(names))
    if owner is None:
        owner = by_shape(solid, len(names))
        if owner is None:
            sys.exit(f'Could not find {len(names)} separate things on the sheet. Ask for clear empty space between each one.')
        print('no clear space between the things: told apart by shape, check the preview')

    lum = (0.299 * a[..., 0] + 0.587 * a[..., 1] + 0.114 * a[..., 2]) * alpha
    gy, gx = np.gradient(lum)
    detail = np.hypot(gx, gy) * alpha

    out = SECTIONS if sections else OUT
    os.makedirs(out, exist_ok=True)
    shown = []
    for number, name in enumerate(names, start=1):
        crop = name.endswith('+')
        name = name.rstrip('+')
        ys, xs = np.where(owner == number)
        x0, x1, y0, y1 = int(xs.min()), int(xs.max()) + 1, int(ys.min()), int(ys.max()) + 1
        # Its own pixels and the soft edge around them; never a neighbor's.
        mine = ~(solid & (owner != number))[y0:y1, x0:x1]
        part = a[y0:y1, x0:x1].copy()
        part[..., 3] *= mine
        whole = Image.fromarray(part.astype(np.uint8), 'RGBA')
        w, h = whole.size

        big = whole.copy()
        big.thumbnail((WHOLE, WHOLE), Image.LANCZOS)
        if not sections:
            big.save(os.path.join(out, f'{name}.webp'), 'WEBP', quality=82, method=6)

        if crop:
            side = min(w, h, int(0.5 * max(w, h)))
            cx, cy = best_square(detail[y0:y1, x0:x1] * mine, side)
            small = whole.crop((cx, cy, cx + side, cy + side)).resize((THUMB, THUMB), Image.LANCZOS)
        else:
            fitted = whole.copy()
            fitted.thumbnail((THUMB, THUMB), Image.LANCZOS)
            small = Image.new('RGBA', (THUMB, THUMB), (0, 0, 0, 0))
            small.paste(fitted, ((THUMB - fitted.width) // 2, (THUMB - fitted.height) // 2))
        files = [f'{name}.webp'] if sections else [f'{name}.webp', f'{name}.thumb.webp']
        small.save(os.path.join(out, files[-1]), 'WEBP', quality=80, method=6)

        kb = ' + '.join(f'{os.path.getsize(os.path.join(out, f)) / 1024:.1f} KB' for f in files)
        print(f'{name}: {w}x{h}{", cropped" if crop else ""}; {kb}')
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
    p.add_argument('--sections', action='store_true', help="the names are the list's sections; write assets/sections/<key>.webp")
    args = p.parse_args()
    if not args.index:
        if not args.sheet or not args.names:
            p.error('give a sheet and the names on it, or --index')
        cut(args.sheet, [n.strip() for n in args.names.split(',') if n.strip()], args.contact, sections=args.sections)
    if not args.sections:
        write_index()


if __name__ == '__main__':
    main()
