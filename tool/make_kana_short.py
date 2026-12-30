#!/usr/bin/env python3
"""Build a 16 second vertical Kana Short for LinguaTomo with Pillow + ffmpeg.

Reusable template for the "Kana in 15 seconds" series. No Remotion or cloud
service needed: frames are drawn locally and piped straight to ffmpeg.

Example:
    python tool/make_kana_short.py --kana き --romaji ki --strokes 3 \
        --word 木 --word-romaji ki --word-meaning tree \
        --out marketing/demo/kana_ki_16s.mp4

Outputs: the MP4, a JPG cover next to it, and a .txt file with a ready title
and description for YouTube Shorts / TikTok / Reels.
"""
from __future__ import annotations

import argparse
import math
import shutil
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
W, H = 1080, 1920
FPS = 30
DURATION = 16.0

FONT_BOLD = r"C:\Windows\Fonts\segoeuib.ttf"
FONT_SEMI = r"C:\Windows\Fonts\seguisb.ttf"
FONT_REG = r"C:\Windows\Fonts\segoeui.ttf"
FONT_JP = r"C:\Windows\Fonts\YuGothB.ttc"

CREAM = (255, 249, 242)
PEACH = (255, 232, 214)
SAKURA = (245, 216, 213)
CHARCOAL = (45, 52, 54)
MUTED = (122, 106, 95)
PERSIMMON = (217, 79, 69)
MATCHA = (111, 143, 61)
WHITE = (255, 255, 255)


def font(path: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(path, size=size)


def clamp(v: float) -> float:
    return max(0.0, min(1.0, v))


def ease_out(v: float) -> float:
    v = clamp(v)
    return 1 - (1 - v) ** 3


def ease_in_out(v: float) -> float:
    v = clamp(v)
    return v * v * (3 - 2 * v)


def build_background() -> Image.Image:
    base = Image.new("RGB", (W, H), CREAM)
    d = ImageDraw.Draw(base)
    for y in range(H):
        t = y / H
        d.line([(0, y), (W, y)], fill=(255, int(249 + (232 - 249) * t), int(242 + (214 - 242) * t)))
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([-320, -300, 620, 520], fill=(255, 196, 170, 120))
    gd.ellipse([600, 1280, 1500, 2100], fill=(214, 226, 185, 130))
    gd.ellipse([-260, 1100, 420, 1680], fill=(245, 216, 213, 150))
    glow = glow.filter(ImageFilter.GaussianBlur(150))
    return Image.alpha_composite(base.convert("RGBA"), glow).convert("RGB")


BG = build_background()

LOGO = Image.open(ROOT / "web" / "icons" / "Icon-512.png").convert("RGBA")
WRITE_SCREEN = Image.open(ROOT / "store" / "screens" / "write.png").convert("RGB")
if WRITE_SCREEN.size != (W, H):
    WRITE_SCREEN = WRITE_SCREEN.resize((W, H), Image.Resampling.LANCZOS)
WRITE_BIG = WRITE_SCREEN.resize((int(W * 1.04), int(H * 1.04)), Image.Resampling.LANCZOS)


def rounded_mask(w: int, h: int, r: int) -> Image.Image:
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, w - 1, h - 1], radius=r, fill=255)
    return m


LOGO_MASK_CACHE: dict[int, Image.Image] = {}


def paste_logo(img: Image.Image, cx: int, cy: int, size: int) -> None:
    if size not in LOGO_MASK_CACHE:
        LOGO_MASK_CACHE[size] = rounded_mask(size, size, int(size * 0.24))
    logo = LOGO.resize((size, size), Image.Resampling.LANCZOS)
    img.paste(logo, (cx - size // 2, cy - size // 2), LOGO_MASK_CACHE[size])


def wrap(draw: ImageDraw.ImageDraw, text: str, fnt, max_w: int) -> list[str]:
    words = text.split()
    lines: list[str] = []
    cur = ""
    for w in words:
        test = (cur + " " + w).strip()
        if draw.textlength(test, font=fnt) <= max_w:
            cur = test
        else:
            if cur:
                lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines


def pill(d: ImageDraw.ImageDraw, text: str, cx: int, cy: int, fnt, fg, bg, pad_x=30, pad_y=14):
    tw = d.textlength(text, font=fnt)
    bbox = d.textbbox((0, 0), text, font=fnt)
    th = bbox[3] - bbox[1]
    y0 = cy - th / 2 - pad_y
    y1 = cy + th / 2 + pad_y
    d.rounded_rectangle([cx - tw / 2 - pad_x, y0, cx + tw / 2 + pad_x, y1], radius=int((y1 - y0) / 2), fill=bg)
    d.text((cx, cy - 2), text, font=fnt, fill=fg, anchor="mm")


def draw_hook(frame: Image.Image, t: float, args) -> None:
    # Title pill
    a = ease_out(t / 0.5)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    pill(d, "KANA IN 15 SECONDS", W // 2, 190 - int((1 - a) * 40), font(FONT_BOLD, 34), WHITE, PERSIMMON + (int(255 * a),))
    frame.paste(layer, (0, 0), layer)

    # Kana scale-pop
    p = ease_out((t - 0.15) / 0.55)
    scale = 0.84 + 0.16 * p
    size = int(430 * scale)
    kana_img = Image.new("RGBA", (size + 120, size + 140), (0, 0, 0, 0))
    kd = ImageDraw.Draw(kana_img)
    kfont = font(FONT_JP, size)
    kd.text((kana_img.width // 2, kana_img.height // 2 - 6), args.kana, font=kfont, fill=CHARCOAL + (int(255 * p),), anchor="mm")
    frame.paste(kana_img, (W // 2 - kana_img.width // 2, 690 - kana_img.height // 2), kana_img)

    # Romaji and meaning
    a2 = ease_out((t - 0.75) / 0.45)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.text((W // 2, 1040 + int((1 - a2) * 30)), args.romaji, font=font(FONT_BOLD, 82), fill=PERSIMMON + (int(255 * a2),), anchor="mm")
    d.text((W // 2, 1130 + int((1 - a2) * 20)), f"the hiragana for {args.romaji}", font=font(FONT_SEMI, 40), fill=MUTED + (int(255 * a2),), anchor="mm")
    frame.paste(layer, (0, 0), layer)

    # Three floating dots decorate
    a3 = ease_out((t - 1.0) / 0.5)
    if a3 > 0:
        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        for i, (x, y, col) in enumerate([(165, 470, PEACH), (905, 560, SAKURA), (895, 1290, (214, 226, 185))]):
            d.ellipse([x - 24, y - 24 + math.sin(t * 2 + i) * 8, x + 24, y + 24 + math.sin(t * 2 + i) * 8], fill=col + (int(200 * a3),))
        frame.paste(layer, (0, 0), layer)


def draw_strokes(frame: Image.Image, t: float, args) -> None:
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a = ease_out(t / 0.45)
    pill(d, "HOW MANY STROKES?", W // 2, 190 - int((1 - a) * 40), font(FONT_BOLD, 34), WHITE, MATCHA + (int(255 * a),))
    frame.paste(layer, (0, 0), layer)

    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.text((W // 2, 660), args.kana, font=font(FONT_JP, 400), fill=CHARCOAL + (int(255 * a),), anchor="mm")
    a2 = ease_out((t - 0.3) / 0.45)
    d.text((W // 2, 990 + int((1 - a2) * 20)), f"{args.strokes} strokes", font=font(FONT_BOLD, 86), fill=PERSIMMON + (int(255 * a2),), anchor="mm")
    frame.paste(layer, (0, 0), layer)

    # Number chips slide in one by one
    n = int(args.strokes)
    chip_w = 130
    gap = 22
    total = n * chip_w + (n - 1) * gap
    x = (W - total) // 2
    for i in range(n):
        p = ease_out((t - (0.8 + i * 0.35)) / 0.35)
        if p <= 0:
            continue
        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        cx = x + i * (chip_w + gap) + chip_w // 2
        cy = 1160 + int((1 - p) * 24)
        d.rounded_rectangle([cx - chip_w // 2, cy - 52, cx + chip_w // 2, cy + 52], radius=52, fill=WHITE + (int(255 * p),), outline=(232, 214, 198, int(255 * p)), width=3)
        d.text((cx, cy - 2), str(i + 1), font=font(FONT_BOLD, 56), fill=PERSIMMON + (int(255 * p),), anchor="mm")
        frame.paste(layer, (0, 0), layer)
        x = x  # keep position stable

    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a3 = ease_out((t - 2.0) / 0.6)
    for j, line in enumerate(wrap(d, "Top to bottom, left to right. Write it slowly, then try from memory.", font(FONT_SEMI, 40), 860)):
        d.text((W // 2, 1330 + j * 52), line, font=font(FONT_SEMI, 40), fill=MUTED + (int(255 * a3),), anchor="mm")
    frame.paste(layer, (0, 0), layer)


def draw_word(frame: Image.Image, t: float, args) -> None:
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a = ease_out(t / 0.45)
    pill(d, "REAL WORD", W // 2, 190 - int((1 - a) * 40), font(FONT_BOLD, 34), WHITE, PERSIMMON + (int(255 * a),))
    frame.paste(layer, (0, 0), layer)

    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a1 = ease_out((t - 0.2) / 0.45)
    a2 = ease_out((t - 0.75) / 0.45)
    a3 = ease_out((t - 1.2) / 0.5)

    # き -> 木
    d.text((300, 610), args.kana, font=font(FONT_JP, 240), fill=CHARCOAL + (int(255 * a1),), anchor="mm")
    d.text((300, 790), args.romaji, font=font(FONT_BOLD, 42), fill=MUTED + (int(255 * a1),), anchor="mm")
    d.text((540, 610), "→", font=font(FONT_BOLD, 130), fill=PERSIMMON + (int(255 * a2),), anchor="mm")
    d.text((780, 610), args.word, font=font(FONT_JP, 240), fill=CHARCOAL + (int(255 * a2),), anchor="mm")
    d.text((780, 790), args.word_romaji, font=font(FONT_BOLD, 42), fill=MUTED + (int(255 * a2),), anchor="mm")

    # Meaning card
    card_y = 990
    d.rounded_rectangle([150, card_y, 930, card_y + 250], radius=42, fill=WHITE + (int(235 * a3),), outline=(238, 222, 208, int(255 * a3)), width=3)
    d.text((W // 2, card_y + 88), args.word, font=font(FONT_JP, 96), fill=CHARCOAL + (int(255 * a3),), anchor="mm")
    d.text((W // 2, card_y + 180), f"{args.word_romaji} = {args.word_meaning}", font=font(FONT_BOLD, 48), fill=PERSIMMON + (int(255 * a3),), anchor="mm")
    frame.paste(layer, (0, 0), layer)

    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a4 = ease_out((t - 1.7) / 0.5)
    d.text((W // 2, 1370), f"Both the hiragana and the kanji are read {args.romaji}.", font=font(FONT_SEMI, 38), fill=MUTED + (int(255 * a4),), anchor="mm")
    frame.paste(layer, (0, 0), layer)


def draw_app(frame: Image.Image, t: float, args) -> None:
    p = ease_in_out(t / 3.4)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a = ease_out(t / 0.45)
    pill(d, "WRITING STUDIO", W // 2, 190 - int((1 - a) * 40), font(FONT_BOLD, 34), WHITE, PERSIMMON + (int(255 * a),))
    frame.paste(layer, (0, 0), layer)

    # Phone frame with a slow zoom on the real writing screen
    sw, sh = 560, 995
    px = (W - sw) // 2
    py = 270
    shadow = Image.new("RGBA", (sw + 140, sh + 140), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle([50, 58, sw + 60, sh + 70], radius=52, fill=(90, 60, 40, 110))
    shadow = shadow.filter(ImageFilter.GaussianBlur(24))
    frame.paste(shadow, (px - 70, py - 62), shadow)
    d = ImageDraw.Draw(frame)
    d.rounded_rectangle([px - 10, py - 10, px + sw + 10, py + sh + 10], radius=48, fill=(45, 40, 38))

    zoom = 1.02 + 0.035 * p
    big = WRITE_SCREEN.resize((int(sw * zoom), int(sh * zoom)), Image.Resampling.LANCZOS)
    cx = (big.width - sw) // 2
    cy = (big.height - sh) // 2
    shot = big.crop((cx, cy, cx + sw, cy + sh))
    frame.paste(shot, (px, py), rounded_mask(sw, sh, 40))

    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a2 = ease_out((t - 0.4) / 0.5)
    d.text((W // 2, 1400 + int((1 - a2) * 24)), "Trace, copy, then write it from memory.", font=font(FONT_BOLD, 48), fill=CHARCOAL + (int(255 * a2),), anchor="mm")
    d.text((W // 2, 1478), "Hiragana, katakana and curated kanji in LinguaTomo.", font=font(FONT_SEMI, 34), fill=MUTED + (int(255 * a2),), anchor="mm")
    frame.paste(layer, (0, 0), layer)


def draw_end(frame: Image.Image, t: float, args) -> None:
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    p = ease_out(t / 0.6)
    paste_logo(frame, W // 2, 430 - int((1 - p) * 30), 210)
    d = ImageDraw.Draw(frame)
    d.text((W // 2, 660 + int((1 - p) * 20)), "Learn kana free with Leo.", font=font(FONT_BOLD, 66), fill=CHARCOAL + (int(255 * p),), anchor="mm")
    d.text((W // 2, 750), "A warm Japanese learning app with no ads.", font=font(FONT_SEMI, 38), fill=MUTED + (int(255 * p),), anchor="mm")

    a = ease_out((t - 0.45) / 0.5)
    chips = ["Free core course", "No ads", "Works offline"]
    widths = [d.textlength(c, font=font(FONT_SEMI, 32)) + 52 for c in chips]
    total = sum(widths) + 18 * (len(chips) - 1)
    x = (W - total) // 2
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d2 = ImageDraw.Draw(layer)
    for c, w in zip(chips, widths):
        d2.rounded_rectangle([x, 840, x + w, 916], radius=38, fill=WHITE + (int(255 * a),), outline=(238, 222, 208, int(255 * a)), width=3)
        d2.text((x + w / 2, 876), c, font=font(FONT_SEMI, 32), fill=CHARCOAL + (int(255 * a),), anchor="mm")
        x += w + 18
    frame.paste(layer, (0, 0), layer)

    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a2 = ease_out((t - 0.8) / 0.5)
    d.rounded_rectangle([150, 1050, 930, 1250], radius=42, fill=CHARCOAL + (int(245 * a2),))
    d.text((W // 2, 1120), "Google Play: LinguaTomo", font=font(FONT_BOLD, 42), fill=WHITE + (int(255 * a2),), anchor="mm")
    d.text((W // 2, 1190), "Web + free kana trainer: astraiva.app", font=font(FONT_SEMI, 34), fill=(255, 236, 220, int(235 * a2)), anchor="mm")
    frame.paste(layer, (0, 0), layer)

    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a3 = ease_out((t - 1.15) / 0.5)
    d.text((W // 2, 1430), "Try the free kana trainer in your browser.", font=font(FONT_SEMI, 34), fill=MUTED + (int(255 * a3),), anchor="mm")
    d.text((W // 2, 1490), "astraiva.app/tools/hiragana-katakana-trainer.html", font=font(FONT_REG, 28), fill=MUTED + (int(230 * a3),), anchor="mm")
    frame.paste(layer, (0, 0), layer)


SCENES = [
    (0.0, 2.6, draw_hook),
    (2.6, 6.2, draw_strokes),
    (6.2, 10.2, draw_word),
    (10.2, 13.6, draw_app),
    (13.6, DURATION, draw_end),
]


def render_frame(t: float, args) -> Image.Image:
    frame = BG.copy()
    for start, end, fn in SCENES:
        if start <= t < end:
            fn(frame, t - start, args)
            break
    # Thin progress bar at the very bottom
    d = ImageDraw.Draw(frame)
    d.rectangle([0, H - 10, W, H], fill=(238, 222, 208))
    d.rectangle([0, H - 10, int(W * clamp(t / DURATION)), H], fill=PERSIMMON)
    return frame


def main() -> int:
    parser = argparse.ArgumentParser(description="Make a 16s vertical kana Short for LinguaTomo.")
    parser.add_argument("--kana", default="き")
    parser.add_argument("--romaji", default="ki")
    parser.add_argument("--strokes", type=int, default=3)
    parser.add_argument("--word", default="木")
    parser.add_argument("--word-romaji", default="ki")
    parser.add_argument("--word-meaning", default="tree")
    parser.add_argument("--out", default="marketing/demo/kana_ki_16s.mp4")
    parser.add_argument("--cover-time", type=float, default=1.5)
    args = parser.parse_args()

    out = Path(args.out)
    if not out.is_absolute():
        out = ROOT / out
    out.parent.mkdir(parents=True, exist_ok=True)

    ffmpeg = shutil.which("ffmpeg")
    if not ffmpeg:
        print("ffmpeg not found on PATH", file=sys.stderr)
        return 2

    cmd = [
        ffmpeg, "-y", "-loglevel", "error",
        "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
        "-an", "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-pix_fmt", "yuv420p",
        "-movflags", "+faststart", str(out),
    ]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    total = int(DURATION * FPS)
    cover = None
    cover_idx = int(args.cover_time * FPS)
    try:
        for i in range(total):
            t = i / FPS
            frame = render_frame(t, args)
            if i == cover_idx:
                cover = frame.copy()
            proc.stdin.write(frame.tobytes())
            if i % 60 == 0:
                print(f"frame {i}/{total}", flush=True)
    finally:
        proc.stdin.close()
        rc = proc.wait()
    if rc != 0:
        print("ffmpeg failed", file=sys.stderr)
        return rc

    cover_path = out.with_suffix(".jpg")
    if cover is None:
        cover = render_frame(args.cover_time, args)
    cover.save(cover_path, "JPEG", quality=92)

    txt_path = out.with_suffix(".txt")
    title = f"How to write {args.kana} ({args.romaji}) in {args.strokes} strokes | Hiragana #Shorts"
    description = (
        f"Learn to write {args.kana} ({args.romaji}) in {args.strokes} strokes, then meet the word "
        f"{args.word} ({args.word_romaji}, {args.word_meaning}).\n\n"
        "Practice kana free in your browser: https://astraiva.app/tools/hiragana-katakana-trainer.html\n"
        "LinguaTomo is a warm Japanese learning app with a free core course, no ads and no tracking.\n"
        "Android: https://play.google.com/store/apps/details?id=com.astraiva.linguatomo\n"
        "Web: https://jadax.github.io/LinguaTomo-Web/\n\n"
        "#hiragana #japanese #learnjapanese #kana #jlpt"
    )
    txt_path.write_text(f"Title: {title}\n\nDescription:\n{description}\n", encoding="utf-8")

    print("wrote", out, out.stat().st_size, "bytes")
    print("wrote", cover_path, cover_path.stat().st_size, "bytes")
    print("wrote", txt_path)
    return 0


if __name__ == "__main__":
    sys.exit(main())
