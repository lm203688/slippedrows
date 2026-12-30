#!/usr/bin/env python3
"""Compose deep-navy composing-room App Store frames for Compile Errors: Slipped Rows.

Outputs into store/:
    iphone-01..08.png   1320x2868  (iPhone 6.9")
    ipad-01..06.png     2064x2752  (iPad 13")
Raw captures: shots_tall/ (360x780) and shots_wide/ (480x640).
Frame 1 on iPhone is real gameplay with the form HUD and live footer sums.
"""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_DIR = os.path.join(ROOT, "assets", "fonts")
F_BLACK = os.path.join(FONT_DIR, "Lato-Black.ttf")
F_BOLD = os.path.join(FONT_DIR, "Lato-Bold.ttf")
F_MONO = os.path.join(FONT_DIR, "ShareTechMono-Regular.ttf")

BG_TOP = (8, 22, 33)
BG_MID = (19, 45, 64)
BG_BOT = (8, 20, 30)
TEXT = (244, 237, 220)
GOLD = (231, 162, 60)
GOLD_HI = (255, 208, 122)
COPPER = (201, 147, 89)
TEAL = (143, 214, 192)
PAPER = (242, 232, 210)
MUTED = (188, 200, 204)

SHOTS_IPHONE = [
    ("04_page_08_mid.png", "90 FORMS  /  SIX CHAPTERS", "ROTATE A ROW.\nMATCH THE\nFOOTER.", GOLD, "REAL GAMEPLAY  /  LIVE SUMS AND PRINTED FOOTER"),
    ("03_page_01_fresh.png", "FORM 1  /  ONE TAP", "ONE ROW MOVES.\nEVERY COLUMN\nANSWERS.", TEAL, "FORM 1  /  TAP A ROW TO ROTATE LEFT"),
    ("05_page_08_solved.png", "NO GUESSING  /  ONE ANSWER", "FORM SEALED.\nEVERY COLUMN\nAGREES.", TEAL, "CLEAN IMPRESSION AT PAR  /  EVERY TIME"),
    ("07_page_46_exchange.png", "CHAPTER IV  /  THE PRESS FLOOR", "BIGGER FORMS.\nSAME SIMPLE\nROTATION.", COPPER, "FIVE ROWS  /  FIVE COLUMNS  /  LIVE TOTALS"),
    ("08_page_90_final.png", "CHAPTER VI  /  THE FINAL IMPRINT", "SIX ROWS.\nONE LAST\nIMPRINT.", GOLD, "FORM 90  /  SIX COLUMNS TO SQUARE"),
    ("09_ledger_index.png", "SIX CHAPTERS  /  90 FORMS", "OPEN ANY FORM.\nKEEP EVERY\nSEAL.", GOLD, "CLEAN  /  STEADY  /  LATE IMPRESSION"),
    ("10_notes_p1.png", "EIGHT PRESS NOTES", "READ THE PROOF.\nFILE THE NOTE.", COPPER, "EIGHT ORIGINAL NOTES TO UNLOCK"),
    ("13_daily.png", "A FRESH DAILY SLIP", "ONE NEW FORM\nEVERY DAY.", GOLD, "OFFLINE DAILY PUZZLE  /  NO STREAK PRESSURE"),
]
SHOTS_IPAD = [
    ("06_page_16_chapter2.png", "CHAPTER II  /  THE GALLEY RACK", "ROUTINE ROWS.\nNO ROUTINE\nMISTAKES.", TEAL),
    ("01_title.png", "COMPILE ERRORS  /  VOLUME II", "ROTATE A ROW.\nMATCH THE FOOTER.", GOLD),
    ("02_coach.png", "FIRST VISIT  /  THE COMPOSING ROOM", "LEARN IT IN\nONE TAP.", GOLD),
    ("12_manual.png", "FIVE RULES  /  ONE PAGE", "READ THE RULES\nIN A MINUTE.", COPPER),
    ("10_notes_p1.png", "EIGHT PRESS NOTES", "READ THE PROOF.\nFILE THE NOTE.", COPPER),
    ("14_settings.png", "QUIET BY DESIGN", "OFFLINE.\nNO ADS.\nNO ACCOUNTS.", GOLD),
]
FOOTER = "OFFLINE  /  NO ADS  /  NO ACCOUNTS  /  NO IAP"


def font(path, size):
    return ImageFont.truetype(path, size)


def fit_font(path, start, max_width, lines, floor=44):
    size = start
    while size > floor:
        f = font(path, size)
        if max(f.getlength(ln) for ln in lines) <= max_width:
            return f
        size -= 2
    return font(path, floor)


def vertical_gradient(w, h, top, mid, bottom):
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(1, h - 1)
        if t < 0.55:
            k = t / 0.55
            c = tuple(int(top[i] + (mid[i] - top[i]) * k) for i in range(3))
        else:
            k = (t - 0.55) / 0.45
            c = tuple(int(mid[i] + (bottom[i] - mid[i]) * k) for i in range(3))
        d.line([(0, y), (w, y)], fill=c)
    return img


def add_glow(img, cx, cy, rx, ry, color, strength):
    w, h = img.size
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=color + (int(255 * strength),))
    ov = ov.filter(ImageFilter.GaussianBlur(max(rx, ry) * 0.42))
    return Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")


def composing_overlay(img, step, margin_x, color):
    w, h = img.size
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    for y in range(step, h, step):
        d.line([(0, y), (w, y)], fill=color, width=2)
    for x in range(margin_x, w, step):
        d.line([(x, 0), (x, h)], fill=color, width=2)
    # Brass composing room margin.
    d.line([(int(w * 0.085), 0), (int(w * 0.085), h)], fill=(231, 162, 60, 34), width=3)
    return Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")


def add_slip_mark(img, cx, cy, size, color):
    w, h = img.size
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    f0 = font(F_BLACK, int(size))
    text = "21"
    box = d.textbbox((0, 0), text, font=f0)
    d.text((cx - (box[2] - box[0]) / 2 - box[0], cy - (box[3] - box[1]) / 2 - box[1]), text, font=f0, fill=color)
    ov = ov.filter(ImageFilter.GaussianBlur(2))
    return Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")


def add_rings(img, cx, cy, radii, color):
    w, h = img.size
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    for rad, width in radii:
        d.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], outline=color, width=width)
    return Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")


def draw_spaced(draw, text, x, y, fnt, fill, spacing):
    for ch in text:
        draw.text((x, y), ch, font=fnt, fill=fill)
        x += draw.textlength(ch, font=fnt) + spacing
    return x


def draw_block_centered(draw, text, cx, y, fnt, fill, line_gap):
    for line in text.split("\n"):
        tw = draw.textlength(line, font=fnt)
        draw.text((cx - tw / 2.0, y), line, font=fnt, fill=fill)
        y += fnt.size + line_gap
    return y


def rounded_mask(size, radius):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return m


def compose(raw_path, kicker, head, accent, out_size, layout, detail=""):
    W, H = out_size
    base = vertical_gradient(W, H, BG_TOP, BG_MID, BG_BOT)
    base = composing_overlay(base, layout["rule_step"], layout["rule_x"], (231, 162, 60, 11))
    base = add_glow(base, W * 0.10, H * 0.05, W * 0.44, W * 0.44, (231, 162, 60), 0.12)
    base = add_glow(base, W * 0.94, H * 0.74, W * 0.42, W * 0.40, (143, 214, 192), 0.10)
    # Giant brass shifted-sort number behind the device.
    base = add_slip_mark(base, int(W * 0.80), int(layout["shot_min_y"] + layout["shot_w"] * 0.26), int(W * 0.34), (231, 162, 60, 34))
    base = add_rings(base, int(W * 0.78), int(layout["shot_min_y"] + layout["shot_w"] * 0.28), [(int(W * 0.30), 5), (int(W * 0.26), 2)], (231, 162, 60, 40))
    draw = ImageDraw.Draw(base)
    x0 = layout["margin"]
    span = W - 2 * x0
    fk = fit_font(F_MONO, layout["kicker"], span - 40, [kicker], floor=22)
    kw = sum(draw.textlength(ch, font=fk) + layout["kicker_sp"] for ch in kicker)
    kx = (W - kw) / 2.0
    draw.rectangle([x0, layout["kicker_y"] - 2, x0 + 112, layout["kicker_y"] + fk.size + 7], fill=accent)
    draw_spaced(draw, kicker, kx, layout["kicker_y"], fk, accent, layout["kicker_sp"])
    fh = fit_font(F_BLACK, layout["head"], span, head.split("\n"))
    end_y = draw_block_centered(draw, head, W / 2.0, layout["head_y"], fh, TEXT, layout["line_gap"])
    ry = end_y + 10
    draw.line([(W / 2.0 - layout["rule"] / 2.0, ry), (W / 2.0 + layout["rule"] / 2.0, ry)], fill=accent, width=layout["rule_h"])
    if detail:
        fd = fit_font(F_MONO, layout["detail"], span - 60, [detail], floor=16)
        dw = sum(draw.textlength(ch, font=fd) + layout["detail_sp"] for ch in detail)
        draw_spaced(draw, detail, (W - dw) / 2.0, ry + 26, fd, MUTED, layout["detail_sp"])

    shot = Image.open(raw_path).convert("RGB")
    sw = layout["shot_w"]
    sh = int(round(sw * shot.size[1] / shot.size[0]))
    shot = shot.resize((sw, sh), Image.LANCZOS)
    sx = (W - sw) // 2
    sy = max(int(ry + layout["rule_h"] + layout["shot_gap"]), layout["shot_min_y"])
    fr = layout["frame"]
    # Device shadow.
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle([sx - fr + 12, sy - fr + 38, sx + sw + fr + 12, sy + sh + fr + 38], radius=layout["radius"] + 22, fill=(0, 0, 0, 235))
    shadow = shadow.filter(ImageFilter.GaussianBlur(44))
    base = Image.alpha_composite(base.convert("RGBA"), shadow).convert("RGB")
    # Brass composing-frame border.
    frame = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fd = ImageDraw.Draw(frame)
    fd.rounded_rectangle([sx - fr, sy - fr, sx + sw + fr, sy + sh + fr], radius=layout["radius"] + 20,
                         fill=(15, 36, 52, 250), outline=(185, 137, 69, 255), width=7)
    fd.rounded_rectangle([sx - fr + 11, sy - fr + 11, sx + sw + fr - 11, sy + sh + fr - 11], radius=layout["radius"] + 10,
                         outline=(231, 162, 60, 120), width=3)
    base = Image.alpha_composite(base.convert("RGBA"), frame).convert("RGB")
    mask = rounded_mask((sw, sh), layout["radius"])
    base.paste(shot, (sx, sy), mask)
    draw = ImageDraw.Draw(base)
    draw.rounded_rectangle([sx - 2, sy - 2, sx + sw + 2, sy + sh + 2], radius=layout["radius"] + 2,
                           outline=PAPER + (95,), width=layout["border"])
    draw.rounded_rectangle([sx - 8, sy - 8, sx + sw + 8, sy + sh + 8], radius=layout["radius"] + 8,
                           outline=accent + (220,), width=layout["border"])
    cstyle = GOLD + (255,)
    for cx, cy, dx, dy in [(sx - fr + 20, sy - fr + 20, 1, 1), (sx + sw + fr - 20, sy - fr + 20, -1, 1),
                           (sx - fr + 20, sy + sh + fr - 20, 1, -1), (sx + sw + fr - 20, sy + sh + fr - 20, -1, -1)]:
        draw.line([(cx, cy), (cx + dx * 34, cy)], fill=cstyle, width=5)
        draw.line([(cx, cy), (cx, cy + dy * 34)], fill=cstyle, width=5)
    fy = H - layout["footer_y"]
    draw.line([(x0, fy - 26), (W - x0, fy - 26)], fill=(185, 137, 69, 205), width=3)
    ff = fit_font(F_MONO, layout["footer"], span - 40, [FOOTER], floor=18)
    fw = sum(draw.textlength(ch, font=ff) + layout["footer_sp"] for ch in FOOTER)
    draw_spaced(draw, FOOTER, (W - fw) / 2.0, fy, ff, MUTED, layout["footer_sp"])
    return base


LAYOUT_IPHONE = dict(
    margin=66, rule_step=104, rule_x=120, kicker=35, kicker_y=92, kicker_sp=5,
    head=112, head_y=160, line_gap=0, rule=210, rule_h=11,
    detail=22, detail_sp=3,
    shot_w=850, shot_gap=74, shot_min_y=734, radius=56, border=7, frame=24,
    footer=26, footer_y=78, footer_sp=4,
)
LAYOUT_IPAD = dict(
    margin=96, rule_step=126, rule_x=150, kicker=42, kicker_y=98, kicker_sp=7,
    head=138, head_y=168, line_gap=0, rule=270, rule_h=15,
    detail=24, detail_sp=4,
    shot_w=1320, shot_gap=70, shot_min_y=742, radius=64, border=9, frame=30,
    footer=32, footer_y=78, footer_sp=6,
)


def main():
    tall = os.path.join(ROOT, "shots_tall")
    wide = os.path.join(ROOT, "shots_wide")
    out = os.path.join(ROOT, "store")
    os.makedirs(out, exist_ok=True)
    made = 0
    for i, (name, kicker, head, accent, detail) in enumerate(SHOTS_IPHONE, 1):
        img = compose(os.path.join(tall, name), kicker, head, accent, (1320, 2868), LAYOUT_IPHONE, detail)
        p = os.path.join(out, "iphone-%02d.png" % i)
        img.save(p)
        made += 1
        print("wrote", p, img.size)
    for i, (name, kicker, head, accent) in enumerate(SHOTS_IPAD, 1):
        img = compose(os.path.join(wide, name), kicker, head, accent, (2064, 2752), LAYOUT_IPAD)
        p = os.path.join(out, "ipad-%02d.png" % i)
        img.save(p)
        made += 1
        print("wrote", p, img.size)
    print("frames:", made)


if __name__ == "__main__":
    main()