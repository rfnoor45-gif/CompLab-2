#!/usr/bin/env python3
"""Renders the DARB mark into every launcher-icon and launch-image size.

Needs only Pillow. Run from the project root: python3 tool/generate_brand_assets.py
The geometry mirrors lib/shared/widgets/darb_mark.dart and
android/app/src/main/res/drawable/ic_mark.xml; change all three together.
"""
import json
import math
import pathlib

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"
IOS = ROOT / "ios/Runner/Assets.xcassets"

INK_ON_DARK, INK_ON_LIGHT = (242, 243, 243), (18, 20, 21)
RED, DARK = (217, 43, 38), (14, 15, 16)
STROKE = 16
SS = 4  # supersampling factor


def quad(p0, p1, p2, steps=40):
    for i in range(1, steps + 1):
        t = i / steps
        yield tuple(
            (1 - t) ** 2 * a + 2 * (1 - t) * t * b + t * t * c
            for a, b, c in zip(p0, p1, p2)
        )


ROAD = [
    (40, 16), (72, 50),
    *quad((72, 50), (80, 60), (80, 66)),
    *quad((80, 66), (80, 78), (66, 78)),
    (50, 78),
]
END = [(40, 78), (18, 78)]


def outline(points, width):
    left, right = [], []
    for i, (x, y) in enumerate(points):
        (ax, ay), (bx, by) = points[max(i - 1, 0)], points[min(i + 1, len(points) - 1)]
        length = math.hypot(bx - ax, by - ay)
        nx, ny = -(by - ay) / length * width / 2, (bx - ax) / length * width / 2
        left.append((x + nx, y + ny))
        right.append((x - nx, y - ny))
    return left + right[::-1]


def render(size, ink, background=None, scale=0.78):
    """Draws the mark centred, filling `scale` of the canvas."""
    px = size * SS
    image = Image.new("RGBA", (px, px), (*background, 255) if background else (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    unit = px * scale / 100
    # Visual centre of the glyph inside its 100-unit box.
    ox, oy = px / 2 - 51 * unit, px / 2 - 48 * unit
    for points, colour in ((ROAD, ink), (END, RED)):
        draw.polygon([(ox + x * unit, oy + y * unit) for x, y in outline(points, STROKE)], fill=colour)
    image = image.resize((size, size), Image.LANCZOS)
    return image.convert("RGB") if background else image


def main():
    for density, size in dict(mdpi=48, hdpi=72, xhdpi=96, xxhdpi=144, xxxhdpi=192).items():
        render(size, INK_ON_DARK, DARK).save(RES / f"mipmap-{density}/ic_launcher.png")

    icon_set = IOS / "AppIcon.appiconset"
    for entry in json.loads((icon_set / "Contents.json").read_text())["images"]:
        points = float(entry["size"].split("x")[0])
        size = round(points * int(entry["scale"][0]))
        render(size, INK_ON_DARK, DARK).save(icon_set / entry["filename"])

    launch, images = IOS / "LaunchImage.imageset", []
    for suffix, ink in (("", INK_ON_LIGHT), ("Dark", INK_ON_DARK)):
        for factor in (1, 2, 3):
            name = f"LaunchImage{suffix}{'' if factor == 1 else f'@{factor}x'}.png"
            render(112 * factor, ink, scale=1).save(launch / name)
            entry = {"idiom": "universal", "filename": name, "scale": f"{factor}x"}
            if suffix:
                entry["appearances"] = [{"appearance": "luminosity", "value": "dark"}]
            images.append(entry)
    (launch / "Contents.json").write_text(
        json.dumps({"images": images, "info": {"version": 1, "author": "xcode"}}, indent=2) + "\n"
    )


if __name__ == "__main__":
    main()
