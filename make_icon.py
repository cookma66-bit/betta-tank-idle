#!/usr/bin/env python3
"""Erzeugt ein einfaches App-Icon (512x512): Betta-Fisch auf Wasser-Verlauf."""
import math
from PIL import Image, ImageDraw

S = 512
img = Image.new("RGB", (S, S))
d = ImageDraw.Draw(img, "RGBA")
# Wasser-Verlauf
top, bottom = (127, 212, 232), (21, 94, 134)
for y in range(S):
    f = y / S
    d.line([(0, y), (S, y)],
           fill=tuple(int(top[i] + (bottom[i] - top[i]) * f) for i in range(3)))
# Blasen
for (x, y, r) in [(90, 110, 16), (140, 70, 10), (420, 90, 13), (455, 150, 8), (70, 200, 9)]:
    d.ellipse([x - r, y - r, x + r, y + r], outline=(255, 255, 255, 160), width=4)
# Sand
d.ellipse([-80, S - 90, S + 80, S + 60], fill=(232, 216, 168))
# Pflanzen
for x in (60, 452):
    for i in range(-1, 2):
        pts = [(x + i * 14 + math.sin(t / 38 + i) * 10, S - 40 - t) for t in range(0, 150, 6)]
        d.line(pts, fill=(46, 158, 107), width=11, joint="curve")

cx, cy = 280, 250
# Schwanzflosse (Fächer)
tail = [(cx - 60, cy)]
for a in range(-70, 75, 10):
    rad = math.radians(a)
    tail.append((cx - 60 - math.cos(rad) * 150, cy + math.sin(rad) * 165))
d.polygon(tail, fill=(244, 96, 108, 235))
# Rücken- und Bauchflosse
d.polygon([(cx - 40, cy - 45), (cx + 10, cy - 140), (cx + 70, cy - 60)], fill=(244, 96, 108, 230))
d.polygon([(cx - 40, cy + 45), (cx + 20, cy + 140), (cx + 75, cy + 55)], fill=(255, 194, 201, 230))
# Körper
d.ellipse([cx - 85, cy - 62, cx + 115, cy + 62], fill=(215, 38, 61))
for i in range(3):
    x = cx - 25 + i * 34
    d.arc([x - 42, cy - 58, x + 42, cy + 58], start=-65, end=65, fill=(255, 194, 201, 170), width=9)
# Auge
d.ellipse([cx + 62, cy - 26, cx + 88, cy], fill=(20, 32, 43))
d.ellipse([cx + 72, cy - 21, cx + 82, cy - 11], fill=(255, 255, 255))
img.save("assets/icon/icon.png")
# Android-Launcher-Größen
import os
sizes = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
for name, px in sizes.items():
    folder = f"android/app/src/main/res/mipmap-{name}"
    os.makedirs(folder, exist_ok=True)
    img.resize((px, px), Image.LANCZOS).save(f"{folder}/ic_launcher.png")
print("Icon erstellt: assets/icon/icon.png + Android mipmaps")
