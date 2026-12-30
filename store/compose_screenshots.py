"""Frame real simulator screenshots (CI artifact `shots`) for the App Store 6.9 inch slot.
Usage: python store/compose_screenshots.py <shots folder> <output folder>"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
SRC, OUT = Path(sys.argv[1]), Path(sys.argv[2]); OUT.mkdir(parents=True, exist_ok=True)
W, H = 1320, 2868
BONE, INK, AMBER = (247, 241, 227), (26, 26, 26), (217, 126, 42)
SHOTS = [('map-light', 'See where you can fish'), ('trout-light', 'Winter trout stocking dates'),
         ('detail-light', 'Know the rules before you go'), ('spots-light', 'Find the nearest spot'),
         ('permits-light', 'Licenses in plain language')]
font = ImageFont.truetype('C:/Windows/Fonts/georgiab.ttf', 92)
for n, (name, title) in enumerate(SHOTS, 1):
    im = Image.new('RGB', (W, H), BONE); d = ImageDraw.Draw(im)
    assert d.textlength(title, font=font) < W - 60, title
    d.text((W / 2, 190), title, font=font, fill=INK, anchor='mm')
    d.rectangle((W / 2 - 70, 278, W / 2 + 70, 286), fill=AMBER)
    s = Image.open(SRC / f'{name}.png').convert('RGB')
    w = 1130; s = s.resize((w, round(s.height * w / s.width)), Image.LANCZOS)
    x, y, r = (W - w) // 2, 370, 90
    m = Image.new('L', s.size, 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, w, s.height + r), r, fill=255)
    d.rounded_rectangle((x - 10, y - 10, x + w + 10, H + r), r + 10, fill=INK)
    im.paste(s, (x, y), m); im.save(OUT / f'{n:02d}_{name.split("-")[0]}.png')
print(len(SHOTS), 'done')
