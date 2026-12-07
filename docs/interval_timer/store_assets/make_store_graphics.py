"""Store graphics for Interval Timer: the Play feature graphic (1024x500)
and the 512px store icon, in the same family style as Flags of the World.

Run from the repo root: python docs/interval_timer/store_assets/make_store_graphics.py
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
APP = HERE.parents[2] / "apps" / "interval_timer"
FONTS = APP / "assets" / "google_fonts"

PAPER = (243, 234, 215)
TEAL = (31, 92, 99)
TERRACOTTA = (180, 73, 45)
INK = (42, 33, 24)
MUTED = (101, 85, 63)

K = 2  # drawn at 2x, then scaled down


SHARED_FONTS = HERE.parents[2] / "packages" / "shared_app_core" / "assets" / "google_fonts"


def font(name, size):
    path = FONTS / name
    if not path.exists():
        path = SHARED_FONTS / name
    return ImageFont.truetype(str(path), int(size * K))


def stripes(d, y, w, h):
    step, x, i = 26 * K, -h, 0
    colours = [TERRACOTTA, None, TEAL, None]
    while x < w + h:
        c = colours[i % 4]
        if c:
            d.polygon([(x, y + h), (x + step, y + h), (x + step + h, y), (x + h, y)], fill=c)
        x += step
        i += 1


def feature_graphic():
    W, H = 1024 * K, 500 * K
    img = Image.new("RGB", (W, H), PAPER)
    d = ImageDraw.Draw(img)
    stripes(d, 0, W, 14 * K)
    stripes(d, H - 14 * K, W, 14 * K)

    # The app icon, rounded, with a soft shadow.
    size = 276 * K
    icon = Image.open(APP / "assets" / "icon" / "icon.png").convert("RGBA").resize((size, size), Image.LANCZOS)
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, size - 1, size - 1), int(size * 0.22), fill=255)
    x0, y0 = 74 * K, (H - size) // 2
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((x0, y0 + 10 * K, x0 + size, y0 + size + 10 * K), int(size * 0.22), fill=(90, 70, 40, 90))
    img.paste(shadow.filter(ImageFilter.GaussianBlur(14 * K)), (0, 0), shadow.filter(ImageFilter.GaussianBlur(14 * K)))
    img.paste(icon, (x0, y0), mask)

    tx = 410 * K
    d.text((tx, 122 * K), "FOREVER FREE", font=font("Inter-SemiBold.ttf", 21), fill=MUTED)
    title = font("Nunito-Bold.ttf", 80)
    d.text((tx, 146 * K), "Interval", font=title, fill=INK)
    d.text((tx, 228 * K), "Timer", font=title, fill=INK)
    d.text((tx, 336 * K), "Work, rest, repeat. Follow the beeps.", font=font("Inter-SemiBold.ttf", 29), fill=MUTED)

    pill = font("Inter-SemiBold.ttf", 21)
    label = "FREE  ·  OFFLINE  ·  NO ADS"
    tw = d.textlength(label, font=pill)
    py = 386 * K
    d.rounded_rectangle((tx, py, tx + tw + 36 * K, py + 42 * K), 21 * K, outline=TERRACOTTA, width=3 * K)
    d.text((tx + 18 * K, py + 21 * K), label, font=pill, fill=TERRACOTTA, anchor="lm")

    img.resize((1024, 500), Image.LANCZOS).save(HERE / "feature_graphic_1024x500.png")


def store_icon():
    Image.open(APP / "assets" / "icon" / "icon.png").convert("RGB").resize((512, 512), Image.LANCZOS).save(HERE / "icon_512.png")


if __name__ == "__main__":
    feature_graphic()
    store_icon()
    print("ok")
