"""Launcher icon layers for Interval Timer from the owner's ChatGPT art.

Run from apps/interval_timer: python assets/icon/source/make_icons.py
Then: dart run flutter_launcher_icons
"""
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
OUT = HERE.parent
SIZE = 1024
# Android crops adaptive icons to a circle of 66% of the canvas; keep the
# stopwatch (crown included) inside about 62% of it.
FG_SPAN = 0.62


def solid_bbox(img, threshold=128):
    alpha = img.getchannel("A").point(lambda a: 255 if a >= threshold else 0)
    return alpha.getbbox()


def centered(src, span):
    img = Image.open(HERE / src).convert("RGBA")
    art = img.crop(solid_bbox(img))
    scale = SIZE * span / max(art.size)
    art = art.resize((round(art.width * scale), round(art.height * scale)), Image.LANCZOS)
    canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    canvas.alpha_composite(art, ((SIZE - art.width) // 2, (SIZE - art.height) // 2))
    return canvas


def main():
    full = Image.open(HERE / "full_1254.png").convert("RGB").resize((SIZE, SIZE), Image.LANCZOS)
    full.save(OUT / "icon.png")
    centered("foreground_1254.png", FG_SPAN).save(OUT / "icon_foreground.png")
    mono = centered("black_1254.png", FG_SPAN)
    # Themed icons use only the alpha; make the shape pure white for clarity.
    white = Image.new("RGBA", mono.size, (255, 255, 255, 255))
    white.putalpha(mono.getchannel("A"))
    white.save(OUT / "icon_monochrome.png")
    r, g, b = full.getpixel((20, 20))
    print(f"background #{r:02X}{g:02X}{b:02X}")


if __name__ == "__main__":
    main()
