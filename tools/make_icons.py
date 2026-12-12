"""Generates the launcher icon (5 densities) and the splash logo with PIL."""
from PIL import Image, ImageDraw
import os

GREEN, RED, BLUE, CREAM = (15, 107, 79), (154, 47, 47), (31, 78, 121), (255, 253, 247)
S = 1024

def rounded(size, radius_ratio):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    r = int(size * radius_ratio)
    d.rounded_rectangle([0, 0, size - 1, size - 1], radius=r, fill=GREEN)
    pad = int(size * 0.17)
    top = int(size * 0.235)
    bot = size - int(size * 0.19)
    card_r = int(size * 0.06)
    # red header band + cream body
    d.rounded_rectangle([pad, top, size - pad, bot], radius=card_r, fill=RED)
    band = int(size * 0.115)
    d.rounded_rectangle([pad, top + band, size - pad, bot], radius=card_r, fill=CREAM)
    # 3x2 grid of dots in the three calendar colours
    colors = [GREEN, RED, BLUE]
    cell = (size - 2 * pad) / 3.0
    gy0 = top + band + int(size * 0.045)
    gy1 = bot - int(size * 0.05)
    rows = 2
    h = (gy1 - gy0) / rows
    dot = int(min(cell, h) * 0.42)
    for r in range(rows):
        for c in range(3):
            cx = pad + cell * c + cell / 2
            cy = gy0 + h * r + h / 2
            d.rounded_rectangle([cx - dot / 2, cy - dot / 2, cx + dot / 2, cy + dot / 2],
                                radius=int(dot * 0.28), fill=colors[c])
    return img

base = rounded(S, 0.22)
res = os.path.join(os.path.dirname(__file__), "..", "app", "src", "main", "res")
for folder, px in [("mipmap-mdpi", 48), ("mipmap-hdpi", 72), ("mipmap-xhdpi", 96),
                   ("mipmap-xxhdpi", 144), ("mipmap-xxxhdpi", 192)]:
    d = os.path.join(res, folder)
    os.makedirs(d, exist_ok=True)
    base.resize((px, px), Image.LANCZOS).save(os.path.join(d, "ic_launcher.png"))
d = os.path.join(res, "drawable-nodpi")
os.makedirs(d, exist_ok=True)
base.resize((512, 512), Image.LANCZOS).save(os.path.join(d, "splash_logo.png"))
print("icons written")
