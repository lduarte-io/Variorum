#!/usr/bin/env python3
"""The capture box in a recorded tap, measured picture by picture.

    python3 vm-296-rise-frames.py <folder of NNNN.png>

One line a picture, in points of the phone's screen, 402 wide:
  frame    the box's dashed frame: its top edge, its foot and its height; "one edge at N" when only one edge is in sight;
           "none" when no frame is drawn
  caret    the top of the text caret and its place from the left edge: 32 is before the first letter; "none" in a picture
           where it is blinked off or covered
  bar      the bottom bar's hairline, which is its top edge
  strip    the bar's colour begun over the page's paper with no hairline to it: where it begins; "none" when there is none
It reads the light look on the paper, the caret blue and the bar's ground green, which is what a fresh library on the
run's simulator wears. Tried on the first turn's recorded tap, it gives the tops, heights and carets of section 10.10's table.
The record: vm-296-capture-box-lags.md, 10.9 and 10.10.
"""
import glob
import os
import sys

import numpy as np
from PIL import Image

WIDTH = 402.0


def runs(rows):
    """Consecutive row numbers, as (first, last)."""
    out = []
    for row in rows:
        if out and row == out[-1][1] + 1:
            out[-1][1] = row
        else:
            out.append([row, row])
    return out


def measure(path):
    picture = np.asarray(Image.open(path).convert("RGB")).astype(int)
    scale = picture.shape[1] / WIDTH
    at = lambda points: int(round(points * scale))
    red, green, blue = picture[..., 0], picture[..., 1], picture[..., 2]

    # The left margin, where nothing is drawn but grounds and the bar's hairline.
    margin = picture[:, at(3):at(9)].mean(axis=1)
    paper = margin.min(axis=1) > 248
    room = (margin[:, 1] - margin[:, 0] > 5) & (margin[:, 0] > 220)
    hairline = (margin[:, 0] < 212) & (margin[:, 1] > 215) & (margin[:, 1] - margin[:, 0] > 14)
    first = at(120)
    lines = [a for a, b in runs(np.flatnonzero(hairline)) if a > first and (b - a) <= at(2)]
    bar = lines[0] / scale if lines else None
    strip = None
    for a, b in runs(np.flatnonzero(room)):
        if a > first and (b - a) / scale > 3 and paper[a - at(4):a].any() and not any(abs(a - line) <= at(2) for line in lines):
            strip = a / scale
            break

    # The frame's edges are rows of dashes 4 on and 3 off, a point thick, on the paper: about four sevenths of the row is ink.
    # The hint's own rows can be as dark, so the end of the row, past the hint, is asked too.
    dashed = lambda left, right: (picture[:, at(left):at(right)].sum(axis=2) < 3 * 225).mean(axis=1)
    whole, end = dashed(40, 362), dashed(335, 370)
    on = (whole > 0.45) & (whole < 0.70) & (end > 0.35) & (end < 0.80)
    edges = [(a + b + 1) / 2 / scale for a, b in runs(np.flatnonzero(on & paper))
             if a > first and (b - a + 1) <= at(2)]

    # The caret: a tall, narrow run of strong blue anywhere along the box's one line of text.
    strong = (blue - red > 90) & (blue - green > 50)
    caret = None
    left, right = at(28), at(374)
    for a, b in runs(np.flatnonzero(strong[:, left:right].any(axis=1))):
        columns = np.flatnonzero(strong[a:b + 1, left:right].mean(axis=0) > 0.7)
        if (b - a) / scale > 12 and columns.size and (columns[-1] - columns[0]) / scale < 6:
            caret = (a / scale, (columns[0] + left) / scale)
            break
    return edges, caret, bar, strip


def main():
    say = lambda value: "none" if value is None else f"{value:.1f}"
    for path in sorted(glob.glob(os.path.join(sys.argv[1], "*.png"))):
        edges, caret, bar, strip = measure(path)
        frame = "none"
        if len(edges) == 1:
            frame = f"one edge at {edges[0]:.1f}"
        elif edges:
            frame = f"top {edges[0]:.1f} foot {edges[-1]:.1f} height {edges[-1] - edges[0]:.1f}"
        place = "none" if caret is None else f"{caret[0]:.1f} at x {caret[1]:.1f}"
        print(f"{os.path.basename(path)[:-4]} | frame {frame} | caret {place} | bar {say(bar)} | strip {say(strip)}")


main()
