#!/usr/bin/env python3
"""Generates app icon and native splash assets (45 degree dumbbell).

Same geometry as `DumbbellPainter` in lib/core/widgets/dumbbell_logo.dart.
Requires Pillow. Run from the project root:  python tool/generate_icons.py
"""
from pathlib import Path

from PIL import Image, ImageDraw

INK = (18, 18, 18, 255)       # #121212
PAPER = (242, 242, 242, 255)  # #F2F2F2
BG = (249, 249, 251, 255)     # #F9F9FB
SS = 4                        # supersampling

# (x0, x1, half_height, radius); 1 unit = total dumbbell length.
HANDLE = (-0.23, 0.23, 0.054, 0.0)
PLATES = ((0.208, 0.322, 0.283, 0.057),
          (0.346, 0.438, 0.184, 0.046),
          (0.466, 0.500, 0.074, 0.017))


def shapes():
    yield HANDLE
    for x0, x1, h, r in PLATES:
        yield (x0, x1, h, r)
        yield (-x1, -x0, h, r)


def dumbbell(size, unit, color):
    n, u = size * SS, unit * SS
    layer = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    c = n / 2
    for x0, x1, h, r in shapes():
        d.rounded_rectangle(
            [c + x0 * u, c - h * u, c + x1 * u, c + h * u], radius=r * u, fill=color)
    layer = layer.rotate(45, resample=Image.BICUBIC)  # counter-clockwise "/"
    return layer.resize((size, size), Image.LANCZOS)


def svg(size, unit):
    body = "\n    ".join(
        f'<rect x="{x0*unit:.1f}" y="{-h*unit:.1f}" width="{(x1-x0)*unit:.1f}" '
        f'height="{2*h*unit:.1f}" rx="{r*unit:.1f}"/>'
        for x0, x1, h, r in shapes())
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}">\n'
            f'  <rect width="{size}" height="{size}" fill="#F9F9FB"/>\n'
            f'  <g fill="#121212" transform="translate({size//2} {size//2}) rotate(-45)">\n'
            f'    {body}\n  </g>\n</svg>\n')


def main():
    icon_dir, splash_dir = Path("assets/icon"), Path("assets/splash")
    icon_dir.mkdir(parents=True, exist_ok=True)
    splash_dir.mkdir(parents=True, exist_ok=True)

    icon = Image.new("RGBA", (1024, 1024), BG)
    icon.alpha_composite(dumbbell(1024, 756, INK))
    icon.save(icon_dir / "app_icon.png")

    fg = dumbbell(1024, 610, INK)  # inside the Android safe zone
    fg.save(icon_dir / "app_icon_foreground.png")
    fg.save(icon_dir / "app_icon_monochrome.png")
    (icon_dir / "app_icon.svg").write_text(svg(1024, 756))

    # 1152 px = 288 dp: same on-screen size as DumbbellLogo(size: 150).
    dumbbell(1152, 648, INK).save(splash_dir / "logo_light.png")
    dumbbell(1152, 648, PAPER).save(splash_dir / "logo_dark.png")
    print("Assets written")


if __name__ == "__main__":
    main()
