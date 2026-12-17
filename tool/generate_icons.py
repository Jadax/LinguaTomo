"""Generate every install/store icon from the Leo face master artwork.

The Play Store listing, Android launcher, iOS app icon and web/PWA icons must
show the same Leo identity. Keep this script as the single source of truth:
run it after replacing assets/branding/leo-face-icon-512.png.

Usage:
    python tool/generate_icons.py
"""

from __future__ import annotations

import json
from collections import deque
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
MASTER = ROOT / "assets" / "branding" / "leo-face-icon-512.png"
ANDROID_RES = ROOT / "android" / "app" / "src" / "main" / "res"
IOS_ICONS = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
WEB_ICONS = ROOT / "web" / "icons"
WEB_ROOT = ROOT / "web"

LEGACY_MIPMAPS = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}
# Adaptive icon foreground canvas in dp; the artwork occupies 72dp of 108dp so
# every launcher mask keeps the ears and chin inside the safe zone.
ADAPTIVE_CANVAS_DP = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}

WHITE_THRESHOLD = 735  # sum of RGB channels; near-white corner mask


def full_bleed_master() -> tuple[Image.Image, tuple[int, int, int]]:
    """Return the master with its rounded white corners filled by edge colour."""
    source = Image.open(MASTER).convert("RGB")
    if source.size != (512, 512):
        source = source.resize((512, 512), Image.LANCZOS)
    width, height = source.size
    pixels = source.load()

    # Sample the flat salmon background along the four edges (avoiding corners).
    edge_samples = []
    for x in range(60, width - 60, 8):
        edge_samples.append(pixels[x, 2])
        edge_samples.append(pixels[x, height - 3])
    for y in range(60, height - 60, 8):
        edge_samples.append(pixels[2, y])
        edge_samples.append(pixels[width - 3, y])
    edge = tuple(
        sorted(sample[channel] for sample in edge_samples)[len(edge_samples) // 2]
        for channel in range(3)
    )

    # Flood-fill the near-white rounded-corner mask from the four corners.
    visited = [[False] * width for _ in range(height)]
    queue: deque[tuple[int, int]] = deque()
    for corner in ((0, 0), (width - 1, 0), (0, height - 1), (width - 1, height - 1)):
        queue.append(corner)
        visited[corner[1]][corner[0]] = True

    while queue:
        x, y = queue.popleft()
        r, g, b = pixels[x, y]
        if r + g + b <= WHITE_THRESHOLD:
            continue
        pixels[x, y] = edge
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < width and 0 <= ny < height and not visited[ny][nx]:
                visited[ny][nx] = True
                queue.append((nx, ny))

    return source, edge  # type: ignore[return-value]


def resized(master: Image.Image, size: int, mode: str = "RGB") -> Image.Image:
    return master.resize((size, size), Image.LANCZOS).convert(mode)


def make_android(master: Image.Image, edge: tuple[int, int, int]) -> None:
    for folder, size in LEGACY_MIPMAPS.items():
        target = ANDROID_RES / folder / "ic_launcher.png"
        resized(master, size, "RGBA").save(target, optimize=True)

    for density, canvas in ADAPTIVE_CANVAS_DP.items():
        art_size = round(canvas * 72 / 108)
        foreground = Image.new("RGBA", (canvas, canvas), edge + (0,))
        art = resized(master, art_size, "RGBA")
        offset = (canvas - art_size) // 2
        foreground.alpha_composite(art, (offset, offset))
        target = ANDROID_RES / f"mipmap-{density}" / "ic_launcher_foreground.png"
        foreground.save(target, optimize=True)

    anydpi = ANDROID_RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '</adaptive-icon>\n',
        encoding="utf-8",
    )
    values = ANDROID_RES / "values"
    values.mkdir(parents=True, exist_ok=True)
    colour_hex = "#{:02X}{:02X}{:02X}".format(*edge)
    (values / "colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<resources>\n'
        f'    <color name="ic_launcher_background">{colour_hex}</color>\n'
        '</resources>\n',
        encoding="utf-8",
    )


def make_ios(master: Image.Image) -> None:
    contents = json.loads((IOS_ICONS / "Contents.json").read_text(encoding="utf-8"))
    for entry in contents["images"]:
        if "filename" not in entry:
            continue
        points = float(entry["size"].split("x")[0])
        scale = int(entry["scale"].rstrip("x"))
        pixels = round(points * scale)
        resized(master, pixels, "RGB").save(IOS_ICONS / entry["filename"], optimize=True)


def make_web(master: Image.Image, edge: tuple[int, int, int]) -> None:
    for size in (192, 512):
        resized(master, size, "RGBA").save(WEB_ICONS / f"Icon-{size}.png", optimize=True)
        # Maskable icons keep the artwork inside the central 80% safe zone.
        maskable = Image.new("RGBA", (size, size), edge + (255,))
        art_size = round(size * 0.8)
        art = resized(master, art_size, "RGBA")
        offset = (size - art_size) // 2
        maskable.alpha_composite(art, (offset, offset))
        maskable.save(WEB_ICONS / f"Icon-maskable-{size}.png", optimize=True)
    resized(master, 64, "RGBA").save(WEB_ROOT / "favicon.png", optimize=True)

    # The Play Console listing icon stays the same Leo artwork as the launcher.
    store_dir = ROOT / "build" / "store-listing"
    store_dir.mkdir(parents=True, exist_ok=True)
    resized(master, 512, "RGB").save(store_dir / "play-store-icon-512.png", optimize=True)


def main() -> None:
    master, edge = full_bleed_master()
    master.save(MASTER, optimize=True)
    make_android(master, edge)
    make_ios(master)
    make_web(master, edge)
    print("Icons regenerated from", MASTER.relative_to(ROOT))


if __name__ == "__main__":
    main()
