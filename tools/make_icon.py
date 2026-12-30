#!/usr/bin/env python3
"""Draw the 1024x1024 App Store icon for Compile Errors: Slipped Rows."""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTS = os.path.join(ROOT, "assets", "fonts")
F_MONO = os.path.join(FONTS, "ShareTechMono-Regular.ttf")


def main():
    S = 2048
    img = Image.new("RGB", (S, S), (9, 24, 35))
    d = ImageDraw.Draw(img)
    # Faint composing-room grid and lamp glow.
    for i in range(0, S, 128):
        d.line([(i, 0), (i, S)], fill=(16, 40, 55), width=3)
        d.line([(0, i), (S, i)], fill=(16, 40, 55), width=3)
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([1180, -420, 2450, 860], fill=(231, 162, 60, 80))
    glow = glow.filter(ImageFilter.GaussianBlur(260))
    img = Image.alpha_composite(img.convert("RGBA"), glow).convert("RGB")
    d = ImageDraw.Draw(img)
    # Brass frame.
    d.rounded_rectangle([108, 108, S - 108, S - 108], radius=220, outline=(98, 66, 29), width=58)
    d.rounded_rectangle([108, 108, S - 108, S - 108], radius=220, outline=(231, 162, 60), width=26)
    d.rounded_rectangle([184, 184, S - 184, S - 184], radius=158, outline=(178, 122, 60), width=10)
    # Paper form shadow and sheet.
    d.rounded_rectangle([312, 474, S - 272, S - 388], radius=92, fill=(0, 0, 0, 115))
    d.rounded_rectangle([280, 432, S - 304, S - 430], radius=82, fill=(98, 66, 29))
    d.rounded_rectangle([280, 432, S - 304, S - 430], radius=82, outline=(231, 162, 60), width=22)
    d.rounded_rectangle([360, 516, S - 384, S - 512], radius=42, fill=(242, 232, 210))
    d.rounded_rectangle([360, 516, S - 384, S - 512], radius=42, outline=(169, 154, 124), width=12)
    # Column centers across the full sheet.
    cols = [530, 850, 1170, 1490]
    # Row highlight: row 2 has slipped left.
    d.rounded_rectangle([386, 756, S - 392, 936], radius=32, fill=(231, 162, 60, 70))
    d.rounded_rectangle([386, 756, S - 392, 936], radius=32, outline=(231, 162, 60), width=10)
    vals = [[12, 34, 56, 78], [43, 65, 87, 21], [31, 52, 74, 96]]
    f_num = ImageFont.truetype(F_MONO, 158)
    row_tops = [596, 792, 988]
    for ri, row in enumerate(vals):
        for ci, v in enumerate(row):
            color = (19, 36, 49)
            if ri == 1 and ci == 3:
                color = (152, 49, 39)
            text = str(v)
            box = d.textbbox((0, 0), text, font=f_num)
            w = box[2] - box[0]
            d.text((cols[ci] - w / 2 - box[0], row_tops[ri]), text, font=f_num, fill=color)
    # Live-rule separator and printed footer sums.
    d.line([(430, 1210), (S - 470, 1210)], fill=(54, 83, 106), width=10)
    sums = ["86", "151", "217", "195"]
    f_sum = ImageFont.truetype(F_MONO, 112)
    for ci, text in enumerate(sums):
        box = d.textbbox((0, 0), text, font=f_sum)
        w = box[2] - box[0]
        d.text((cols[ci] - w / 2 - box[0], 1244), text, font=f_sum, fill=(54, 83, 106))
    img = img.resize((1024, 1024), Image.LANCZOS)
    icon = os.path.join(ROOT, "assets", "icon.png")
    web = os.path.join(ROOT, "web", "icon.png")
    os.makedirs(os.path.dirname(web), exist_ok=True)
    img.save(icon)
    img.save(web)
    print("ICON PASS", icon, img.size, img.mode)


if __name__ == "__main__":
    main()
