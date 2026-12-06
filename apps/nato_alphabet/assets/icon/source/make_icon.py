"""Draws the Say the Alphabet launcher icon: a telegram slip with an airmail
edge, a big "A" and its code word, in the Field Notes colours.

Run from apps/nato_alphabet:  python assets/icon/source/make_icon.py
Writes assets/icon/icon.png (full bleed, for iOS and legacy Android),
icon_foreground.png and icon_monochrome.png (Android adaptive and themed
icons). Then: dart run flutter_launcher_icons
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[3]  # apps/nato_alphabet
FONTS = ROOT / "assets" / "google_fonts"
OUT = ROOT / "assets" / "icon"

TEAL = (31, 92, 99)
TEAL_DARK = (20, 62, 67)
CREAM = (251, 245, 232)
TERRACOTTA = (180, 73, 45)
INK = (42, 33, 24)

S = 4096  # drawn at 4x, then scaled down to 1024


def card(scale: float, mono: bool = False) -> Image.Image:
    """The tilted slip on a transparent square of side S."""
    w, h = int(S * 0.60 * scale), int(S * 0.70 * scale)
    r = int(S * 0.05 * scale)
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    fill = (255, 255, 255, 255) if mono else CREAM + (255,)
    d.rounded_rectangle((0, 0, w - 1, h - 1), r, fill=fill)

    # The airmail edge: diagonal stripes along the top, clipped to the card.
    band = int(h * 0.12)
    stripes = Image.new("RGBA", (w, band), (0, 0, 0, 0))
    sd = ImageDraw.Draw(stripes)
    step = int(w * 0.085)
    colours = [TERRACOTTA, None, TEAL, None]
    x, i = -band, 0
    while x < w + band:
        c = colours[i % 4]
        if c is not None:
            sd.polygon([(x, band), (x + step, band), (x + step + band, 0), (x + band, 0)],
                       fill=(0, 0, 0, 0) if mono else c + (255,))
        x += step
        i += 1
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, w - 1, h - 1), r, fill=255)
    top = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    top.paste(stripes, (0, 0))
    if not mono:
        layer = Image.composite(top, layer, Image.composite(
            top.split()[3], Image.new("L", (w, h), 0), mask))
    else:
        # Cut the stripes out of the white card.
        stripe_mask = Image.new("L", (w, h), 0)
        smd = ImageDraw.Draw(stripe_mask)
        x, i = -band, 0
        while x < w + band:
            if colours[i % 4] is not None:
                smd.polygon([(x, band), (x + step, band), (x + step + band, 0), (x + band, 0)], fill=255)
            x += step
            i += 1
        a = layer.split()[3]
        layer.putalpha(Image.composite(Image.new("L", (w, h), 0), a, stripe_mask))

    d = ImageDraw.Draw(layer)
    letter_font = ImageFont.truetype(str(FONTS / "Fraunces-ExtraBold.ttf"), int(h * 0.62))
    word_font = ImageFont.truetype(str(FONTS / "CourierPrime-Bold.ttf"), int(h * 0.12))
    cx = w / 2
    # Letters drawn as cut-outs on the monochrome card.
    def text(xy, s, font, colour, anchor):
        if mono:
            m = Image.new("L", (w, h), 0)
            ImageDraw.Draw(m).text(xy, s, font=font, fill=255, anchor=anchor)
            a = layer.split()[3]
            layer.putalpha(Image.composite(Image.new("L", (w, h), 0), a, m))
        else:
            d.text(xy, s, font=font, fill=colour, anchor=anchor)

    text((cx, band + (h - band) * 0.47), "A", letter_font, TEAL, "mm")
    # "ALFA", letter-spaced like teleprinter tape.
    word = "ALFA"
    gap = h * 0.025
    widths = [word_font.getlength(c) for c in word]
    total = sum(widths) + gap * (len(word) - 1)
    x = cx - total / 2
    for c, cw in zip(word, widths):
        text((x + cw / 2, h * 0.86), c, word_font, INK, "mm")
        x += cw + gap

    rotated = layer.rotate(7, resample=Image.BICUBIC, expand=True)
    canvas = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    canvas.paste(rotated, ((S - rotated.width) // 2, (S - rotated.height) // 2), rotated)
    return canvas


def shadow(c: Image.Image) -> Image.Image:
    a = c.split()[3].filter(ImageFilter.GaussianBlur(S * 0.02))
    sh = Image.new("RGBA", (S, S), TEAL_DARK + (0,))
    sh.putalpha(a.point(lambda v: int(v * 0.8)))
    out = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    out.paste(sh, (int(S * 0.012), int(S * 0.025)), sh)
    return out


def save(img: Image.Image, name: str, rgb: bool = False) -> None:
    img = img.resize((1024, 1024), Image.LANCZOS)
    if rgb:
        img = img.convert("RGB")
    img.save(OUT / name)
    print("wrote", OUT / name)


def main() -> None:
    # Full icon: slip on teal, filling most of the square.
    full = Image.new("RGBA", (S, S), TEAL + (255,))
    c = card(1.0)
    full.alpha_composite(shadow(c))
    full.alpha_composite(c)
    save(full, "icon.png", rgb=True)

    # Adaptive foreground: smaller, so the slip stays inside the 66% safe
    # circle every launcher mask keeps. The background colour is teal.
    c = card(0.66)
    fg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    fg.alpha_composite(shadow(c))
    fg.alpha_composite(c)
    save(fg, "icon_foreground.png")

    # Themed icons (Android 13+) use only the shape: the slip with its
    # stripes and letters cut out.
    save(card(0.66, mono=True), "icon_monochrome.png")


if __name__ == "__main__":
    main()
