"""Generate Play Store marketing screenshots and feature graphic for LinguaTomo.

Inputs: 1080x1920 screenshots captured from the signed release APK on the
Android 16 emulator, stored in store/screens/ (home, quiz, write, photo,
learn, passport).
Outputs: store/marketing/01_*.png .. 06_*.png (1080x1920) and
store/feature_graphic_1024x500.png.

Run: python tool/make_store_assets.py
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
SCREENS = ROOT / "store" / "screens"
OUT = ROOT / "store" / "marketing"
OUT.mkdir(parents=True, exist_ok=True)

W, H = 1080, 1920
FONT_BOLD = r"C:\Windows\Fonts\segoeuib.ttf"
FONT_SEMI = r"C:\Windows\Fonts\seguisb.ttf"
FONT_REG = r"C:\Windows\Fonts\segoeui.ttf"

CREAM = (255, 249, 242)
PEACH = (255, 232, 214)
SAKURA = (245, 216, 213)
CHARCOAL = (45, 52, 54)
MUTED = (122, 106, 95)
PERSIMMON = (217, 79, 69)
CORAL = (255, 107, 107)
MATCHA = (111, 143, 61)
WHITE = (255, 255, 255)
CARD = (255, 255, 255)


def f(path: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(path, size=size)


def make_bg() -> Image.Image:
    base = Image.new("RGB", (W, H), CREAM)
    d = ImageDraw.Draw(base)
    for y in range(H):
        t = y / H
        r = int(255 + (255 - 255) * t)
        g = int(249 + (232 - 249) * t)
        b = int(242 + (214 - 242) * t)
        d.line([(0, y), (W, y)], fill=(r, g, b))
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([-320, -300, 620, 520], fill=(255, 196, 170, 120))
    gd.ellipse([600, 1280, 1500, 2100], fill=(214, 226, 185, 130))
    gd.ellipse([-260, 1100, 420, 1680], fill=(245, 216, 213, 150))
    glow = glow.filter(ImageFilter.GaussianBlur(160))
    return Image.alpha_composite(base.convert("RGBA"), glow).convert("RGB")


BG = make_bg()
SCREEN_IMAGES = {
    key: Image.open(SCREENS / f"{key}.png").convert("RGB")
    for key in ("home", "quiz", "write", "photo", "learn", "passport")
}
LOGO = Image.open(ROOT / "web" / "icons" / "Icon-512.png").convert("RGBA")


def rounded_mask(w: int, h: int, r: int) -> Image.Image:
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, w - 1, h - 1], radius=r, fill=255)
    return m


def pill(d: ImageDraw.ImageDraw, text: str, cx: int, cy: int, fnt, fg, bg, pad_x=26, pad_y=12):
    tw = d.textlength(text, font=fnt)
    bbox = d.textbbox((0, 0), text, font=fnt)
    th = bbox[3] - bbox[1]
    d.rounded_rectangle(
        [cx - tw / 2 - pad_x, cy - th / 2 - pad_y, cx + tw / 2 + pad_x, cy + th / 2 + pad_y],
        radius=int(th / 2 + pad_y),
        fill=bg,
    )
    d.text((cx, cy - 1), text, font=fnt, fill=fg, anchor="mm")


def fit_font(draw: ImageDraw.ImageDraw, text: str, path: str, size: int, max_w: int):
    while size > 24:
        fnt = f(path, size)
        if draw.textlength(text, font=fnt) <= max_w:
            return fnt
        size -= 2
    return f(path, size)


def paste_logo(img: Image.Image, cx: int, cy: int, size: int):
    logo = LOGO.resize((size, size), Image.Resampling.LANCZOS)
    img.paste(logo, (cx - size // 2, cy - size // 2), rounded_mask(size, size, int(size * 0.24)))


def phone_layer(screen_key: str, scale: float = 0.60, center_y: int = 1030) -> Image.Image:
    sw, sh = int(1080 * scale), int(1920 * scale)
    px = (W - sw) // 2
    py = center_y - sh // 2

    layer = BG.copy()
    # soft shadow
    sh_img = Image.new("RGBA", (sw + 180, sh + 180), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sh_img)
    sd.rounded_rectangle([80, 88, sw + 92, sh + 108], radius=64, fill=(90, 60, 40, 110))
    sh_img = sh_img.filter(ImageFilter.GaussianBlur(30))
    layer.paste(sh_img, (px - 90, py - 84), sh_img)

    d = ImageDraw.Draw(layer)
    bezel = 12
    d.rounded_rectangle([px - bezel, py - bezel, px + sw + bezel, py + sh + bezel], radius=56, fill=(45, 40, 38))
    shot = SCREEN_IMAGES[screen_key].resize((sw, sh), Image.Resampling.LANCZOS)
    layer.paste(shot, (px, py), rounded_mask(sw, sh, 44))
    return layer


def top_caption(img: Image.Image, label: str, headline: str, sub: str):
    d = ImageDraw.Draw(img)
    hf = fit_font(d, headline, FONT_BOLD, 72, 980)
    sf = fit_font(d, sub, FONT_SEMI, 36, 980)
    pill(d, label, W // 2, 70, f(FONT_BOLD, 28), WHITE, PERSIMMON, pad_x=26, pad_y=10)
    d.text((W // 2, 156), headline, font=hf, fill=CHARCOAL, anchor="mm")
    d.text((W // 2, 226), sub, font=sf, fill=MUTED, anchor="mm")


def bottom_chips(img: Image.Image, chips: list[str]):
    d = ImageDraw.Draw(img)
    cf = f(FONT_SEMI, 31)
    gap = 14
    widths = [d.textlength(c, font=cf) + 52 for c in chips]
    total = sum(widths) + gap * (len(chips) - 1)
    x = (W - total) / 2
    y = 1832
    for c, w in zip(chips, widths):
        d.rounded_rectangle([x, y - 34, x + w, y + 34], radius=34, fill=WHITE, outline=(238, 222, 208), width=2)
        d.text((x + w / 2, y - 2), c, font=cf, fill=CHARCOAL, anchor="mm")
        x += w + gap


def brand_strip(img: Image.Image):
    d = ImageDraw.Draw(img)
    paste_logo(img, W // 2 - 150, 1770, 58)
    d.text((W // 2 - 108, 1770), "LinguaTomo", font=f(FONT_BOLD, 40), fill=CHARCOAL, anchor="lm")


def save(img: Image.Image, name: str):
    path = OUT / name
    img.save(path, "PNG", optimize=True)
    print("wrote", path, path.stat().st_size)


def shot(key: str, name: str, label: str, headline: str, sub: str, chips: list[str]):
    img = phone_layer(key)
    top_caption(img, label, headline, sub)
    brand_strip(img)
    bottom_chips(img, chips)
    save(img, name)


def make_feature_graphic():
    fw, fh = 1024, 500
    img = Image.new("RGB", (fw, fh), CREAM)
    d = ImageDraw.Draw(img)
    for y in range(fh):
        t = y / fh
        d.line([(0, y), (fw, y)], fill=(int(255), int(247 + (232 - 247) * t), int(238 + (214 - 238) * t)))
    glow = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([-200, -160, 420, 360], fill=(255, 196, 170, 120))
    gd.ellipse([600, 240, 1180, 720], fill=(214, 226, 185, 140))
    glow = glow.filter(ImageFilter.GaussianBlur(90))
    img = Image.alpha_composite(img.convert("RGBA"), glow).convert("RGB")
    d = ImageDraw.Draw(img)

    paste_logo(img, 104, 104, 112)
    d.text((180, 62), "LinguaTomo", font=f(FONT_BOLD, 64), fill=CHARCOAL, anchor="lm")
    d.text((182, 122), "Learn Japanese with Leo", font=f(FONT_SEMI, 32), fill=MUTED, anchor="lm")
    d.text((60, 226), "Free core course.", font=f(FONT_BOLD, 54), fill=CHARCOAL, anchor="lm")
    d.text((60, 290), "No ads. No tracking.", font=f(FONT_BOLD, 54), fill=PERSIMMON, anchor="lm")
    d.text((60, 360), "1,575 words  ·  241 kanji  ·  828 grammar points", font=f(FONT_SEMI, 26), fill=MUTED, anchor="lm")
    d.text((60, 402), "Writing studio  ·  Spaced repetition  ·  Offline", font=f(FONT_SEMI, 26), fill=MUTED, anchor="lm")
    pill(d, "FREE ON GOOGLE PLAY & WEB", 60 + 200, 452, f(FONT_BOLD, 22), WHITE, MATCHA, pad_x=22, pad_y=8)

    # two phone frames on the right
    for key, x, y, sc in (("write", 672, 222, 0.21), ("home", 790, 250, 0.225)):
        sw, sh = int(1080 * sc), int(1920 * sc)
        shot = SCREEN_IMAGES[key].resize((sw, sh), Image.Resampling.LANCZOS)
        shadow = Image.new("RGBA", (sw + 60, sh + 60), (0, 0, 0, 0))
        ImageDraw.Draw(shadow).rounded_rectangle([30, 34, sw + 32, sh + 38], radius=24, fill=(70, 40, 30, 120))
        shadow = shadow.filter(ImageFilter.GaussianBlur(14))
        img.paste(shadow, (x - 30, y - 28), shadow)
        d.rounded_rectangle([x - 5, y - 5, x + sw + 5, y + sh + 5], radius=24, fill=(45, 40, 38))
        img.paste(shot, (x, y), rounded_mask(sw, sh, 20))
        d = ImageDraw.Draw(img)

    path = ROOT / "store" / "feature_graphic_1024x500.png"
    img.save(path, "PNG", optimize=True)
    print("wrote", path, path.stat().st_size)


def main():
    shot("home", "01_home.png", "FREE CORE COURSE", "Learn Japanese with Leo", "Offline lessons, no ads, no subscription required.", ["No ads", "Works offline", "Free core"])
    shot("quiz", "02_words.png", "1,575 WORDS", "Learn words in context", "Listen-first quizzes and romaji recall from day one.", ["Context sentences", "Audio", "5 levels"])
    shot("write", "03_writing.png", "WRITING STUDIO", "Trace, copy, then write it", "Hiragana, katakana and 241 curated kanji.", ["Stroke order", "3 practice stages", "Kana + kanji"])
    shot("photo", "04_snap.png", "SNAP & GRADE", "Write on paper. Snap a check.", "3 free photo checks a day. Unlimited with Plus.", ["On-device OCR", "3 free a day", "Plus unlimited"])
    shot("learn", "05_library.png", "ONE CALM LIBRARY", "Words, grammar and kana together", "828 grammar points from N5 to N1, plus a reader.", ["828 grammar points", "Immersive reader", "Word route"])
    shot("passport", "06_passport.png", "PROFICIENCY PASSPORT", "See every skill grow", "Listening, reading, writing, speaking and culture.", ["6 skill areas", "85 achievements", "FSRS review"])
    make_feature_graphic()


if __name__ == "__main__":
    main()
