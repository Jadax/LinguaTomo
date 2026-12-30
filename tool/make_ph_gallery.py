"""Generate 1280x720 Product Hunt gallery images from the captured app screens.

Run: python tool/make_ph_gallery.py
Output: store/producthunt/01_*.png .. 03_*.png
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
SCREENS = ROOT / "store" / "screens"
OUT = ROOT / "store" / "producthunt"
OUT.mkdir(parents=True, exist_ok=True)

W, H = 1280, 720
FONT_BOLD = r"C:\Windows\Fonts\segoeuib.ttf"
FONT_SEMI = r"C:\Windows\Fonts\seguisb.ttf"
FONT_REG = r"C:\Windows\Fonts\segoeui.ttf"

CREAM = (255, 249, 242)
PEACH = (255, 232, 214)
CHARCOAL = (45, 52, 54)
MUTED = (122, 106, 95)
PERSIMMON = (217, 79, 69)
MATCHA = (111, 143, 61)
WHITE = (255, 255, 255)


def f(path: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(path, size=size)


def bg() -> Image.Image:
    base = Image.new("RGB", (W, H), CREAM)
    d = ImageDraw.Draw(base)
    for x in range(W):
        t = x / W
        d.line([(x, 0), (x, H)], fill=(255, int(249 + (232 - 249) * t), int(242 + (214 - 242) * t)))
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([-240, -220, 460, 380], fill=(255, 196, 170, 115))
    gd.ellipse([820, 380, 1500, 1000], fill=(214, 226, 185, 130))
    glow = glow.filter(ImageFilter.GaussianBlur(120))
    return Image.alpha_composite(base.convert("RGBA"), glow).convert("RGB")


BG = bg()


def mask(w: int, h: int, r: int) -> Image.Image:
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, w - 1, h - 1], radius=r, fill=255)
    return m


def wrap(d: ImageDraw.ImageDraw, text: str, font, max_w: int) -> list[str]:
    words = text.split()
    lines: list[str] = []
    cur = ""
    for w in words:
        test = (cur + " " + w).strip()
        if d.textlength(test, font=font) <= max_w:
            cur = test
        else:
            lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines


def make(screen: str, out: str, kicker: str, headline: str, sub: str, chips: list[str], phone_right: bool = True):
    img = BG.copy()
    d = ImageDraw.Draw(img)

    sw, sh = 300, 533
    px = 880 if phone_right else 100
    py = (H - sh) // 2 - 10
    shadow = Image.new("RGBA", (sw + 100, sh + 100), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle([40, 44, sw + 50, sh + 56], radius=34, fill=(90, 60, 40, 115))
    shadow = shadow.filter(ImageFilter.GaussianBlur(20))
    img.paste(shadow, (px - 50, py - 46), shadow)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([px - 8, py - 8, px + sw + 8, py + sh + 8], radius=34, fill=(45, 40, 38))
    shot = Image.open(SCREENS / f"{screen}.png").convert("RGB").resize((sw, sh), Image.Resampling.LANCZOS)
    img.paste(shot, (px, py), mask(sw, sh, 27))

    tx = 76 if phone_right else 520
    maxw = 700 if phone_right else 680
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([tx, 150, tx + d.textlength(kicker, font=f(FONT_BOLD, 24)) + 44, 200], radius=25, fill=PERSIMMON)
    d.text((tx + 22, 173), kicker, font=f(FONT_BOLD, 24), fill=WHITE, anchor="lm")

    hf = f(FONT_BOLD, 66)
    lines = wrap(d, headline, hf, maxw)
    y = 228
    for line in lines:
        d.text((tx, y), line, font=hf, fill=CHARCOAL)
        y += 78

    sf = f(FONT_SEMI, 29)
    for line in wrap(d, sub, sf, maxw):
        d.text((tx, y + 10), line, font=sf, fill=MUTED)
        y += 40

    cf = f(FONT_SEMI, 25)
    cy = y + 76
    for c in chips:
        w = d.textlength(c, font=cf) + 40
        if tx + w > tx + maxw:
            tx2 = tx
            cy += 54
        d.rounded_rectangle([tx, cy - 23, tx + w, cy + 23], radius=23, fill=WHITE, outline=(238, 222, 208), width=2)
        d.text((tx + w / 2, cy - 1), c, font=cf, fill=CHARCOAL, anchor="mm")
        tx += w + 12

    # brand line
    d.text((76, H - 52), "LinguaTomo  ·  Free on Google Play and the web  ·  No ads", font=f(FONT_SEMI, 24), fill=MUTED)

    path = OUT / out
    img.save(path, "PNG", optimize=True)
    print("wrote", path, path.stat().st_size)


def main():
    make("home", "01_home.png", "FREE CORE COURSE", "Learn Japanese with Leo", "A warm, offline-first companion from your first kana to JLPT N1 grammar. No ads, no tracking.", ["1,575 words", "241 kanji", "828 grammar points"])
    make("write", "02_write.png", "WRITING STUDIO", "Trace, copy, then write it", "Hiragana, katakana and 241 curated kanji with stroke order and three practice stages.", ["46 kana", "Stroke order", "Kana + kanji"], phone_right=False)
    make("photo", "03_snap.png", "SNAP & GRADE", "Write on paper. Snap a check.", "Three free photo handwriting checks a day. Unlimited with optional Plus.", ["On-device OCR", "3 free a day", "Plus unlimited"])


if __name__ == "__main__":
    main()
