"""Draw the app icons.

One shape, drawn at each size rather than scaled from one file, so the strokes
stay crisp on a launcher that shows it small. A crescent with a short list
beside it: the schedule, and what it is kept for.

Run:  python tools/make_icons.py
"""

import pathlib
from PIL import Image, ImageDraw

BASE = pathlib.Path(__file__).resolve().parent.parent
OUT = BASE / "assets"
OUT.mkdir(exist_ok=True)

GREEN_DEEP = (6, 78, 59)
GREEN = (4, 120, 87)
CREAM = (244, 247, 245)
GOLD = (217, 160, 60)


def draw(size, *, background=True, inset=0.0):
    """The icon at `size` px. `inset` leaves room for a launcher that crops."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    s = size

    if background:
        d.rounded_rectangle([0, 0, s - 1, s - 1], radius=int(s * 0.22),
                            fill=GREEN_DEEP)

    pad = s * (0.18 + inset)
    box = s - pad * 2

    # The crescent: one disc, with a second disc taken back out of it.
    cx, cy, r = pad + box * 0.33, pad + box * 0.50, box * 0.33
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=CREAM)
    ox, oy, orr = cx + r * 0.42, cy - r * 0.16, r * 0.86
    d.ellipse([ox - orr, oy - orr, ox + orr, oy + orr],
              fill=GREEN_DEEP if background else (0, 0, 0, 0))

    # Three lines of a schedule, the top one ticked.
    lx = pad + box * 0.72
    lw = box * 0.28
    for i in range(3):
        ly = pad + box * (0.31 + i * 0.19)
        h = max(2, int(box * 0.055))
        colour = GOLD if i == 0 else CREAM
        d.rounded_rectangle([lx, ly, lx + lw, ly + h], radius=h / 2, fill=colour)

    return img


def save(img, name):
    img.save(OUT / name)
    print("wrote", name, img.size)


if __name__ == "__main__":
    save(draw(1024), "icon.png")
    # The adaptive foreground sits on a solid background the launcher paints,
    # and is cropped to a circle on most phones - so it is drawn well inside.
    save(draw(1024, background=False, inset=0.10), "icon_fg.png")
    save(draw(512), "web_512.png")
    save(draw(192), "web_192.png")
    save(draw(512, inset=0.08), "web_maskable_512.png")
    save(draw(192, inset=0.08), "web_maskable_192.png")
    save(draw(64), "favicon.png")
    ico = draw(256)
    ico.save(OUT / "app_icon.ico",
             sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    print("wrote app_icon.ico")
