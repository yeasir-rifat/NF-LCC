"""Generate the DLCC launcher icons for Android and iOS from the logo image.

Source: docs/icon/dlcc-logo-source.png (green V with a rice ear, on white).
The logo is cropped to its own bounds, centred exactly, then scaled down until its
farthest point lies inside Android's 66-unit safe circle, so round launcher
masks never cut the leaves. Every icon uses the same scale, so the logo looks
the same size on Android (round or square), iOS and the store icon.

Run from the repo root (needs Pillow):
    python app/tool/make_launcher_icon.py
"""

from pathlib import Path

from PIL import Image, ImageDraw

APP = Path(__file__).resolve().parents[1]
SRC = APP.parent / "docs" / "icon" / "dlcc-logo-source.png"
RES = APP / "android" / "app" / "src" / "main" / "res"
IOS = APP / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"

BG = (255, 255, 255)
CANVAS, VISIBLE = 108, 72
SAFE_RADIUS = 31  # units; safe zone is 33, keep a small gap


def logo_rgba(src: Image.Image) -> Image.Image:
    """Logo on transparent: alpha from how far a pixel is from white.

    The greens have almost no blue, so the blue channel gives the coverage of
    each pixel; colours are un-blended from white to keep clean edges.
    """
    rgb = src.convert("RGB")
    out = Image.new("RGBA", rgb.size)
    sp, op = rgb.load(), out.load()
    for y in range(rgb.height):
        for x in range(rgb.width):
            r, g, b = sp[x, y]
            a = max(0.0, min(1.0, (250 - b) / 235))
            if a <= 0:
                op[x, y] = (255, 255, 255, 0)
                continue

            def un(v: int) -> int:
                return max(0, min(255, round((v - (1 - a) * 255) / a)))

            op[x, y] = (un(r), un(g), un(b), round(a * 255))
    return out


def centred(logo: Image.Image) -> Image.Image:
    """Crop to the logo's bounding box and centre it on a transparent square."""
    box = logo.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    part = logo.crop(box)
    n = max(part.size)
    out = Image.new("RGBA", (n, n), (255, 255, 255, 0))
    out.alpha_composite(part, ((n - part.width) // 2, (n - part.height) // 2))
    return out


def face_scale(logo: Image.Image) -> float:
    """Source side as a fraction of the visible 72 units, so that every logo
    pixel sits within SAFE_RADIUS of the centre."""
    a = logo.getchannel("A").load()
    n, c = logo.width, logo.width / 2
    far = 0.0
    for y in range(0, n, 2):
        for x in range(0, n, 2):
            if a[x, y] > 40:
                far = max(far, ((x - c) ** 2 + (y - c) ** 2) ** 0.5)
    return min(1.0, SAFE_RADIUS / VISIBLE * n / far)


def square(logo: Image.Image, px: int, scale: float, *, rounded: bool) -> Image.Image:
    """White square icon with the scaled logo (legacy Android, iOS, store)."""
    img = Image.new("RGBA", (px, px), BG + (255,))
    face = round(px * scale)
    off = (px - face) // 2
    img.alpha_composite(logo.resize((face, face), Image.LANCZOS), (off, off))
    if rounded:
        ss = 4
        mask = Image.new("L", (px * ss, px * ss), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            [0, 0, px * ss - 1, px * ss - 1], radius=px * ss * 0.22, fill=255)
        img.putalpha(mask.resize((px, px), Image.LANCZOS))
    return img


def adaptive_layer(logo: Image.Image, px: int, scale: float) -> Image.Image:
    """Logo on the 108-unit canvas, scaled to [scale] of the visible 72."""
    face = round(px * VISIBLE / CANVAS * scale)
    img = Image.new("RGBA", (px, px), (0, 0, 0, 0))
    off = (px - face) // 2
    img.alpha_composite(logo.resize((face, face), Image.LANCZOS), (off, off))
    return img


def main() -> None:
    src = Image.open(SRC)
    logo = centred(logo_rgba(src))
    scale = face_scale(logo)
    print(f"logo scale: {scale:.3f} of the visible icon")
    mono = Image.merge("RGBA", (*Image.new("RGB", logo.size, (255, 255, 255)).split(),
                                logo.getchannel("A")))

    densities = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
    for name, f in densities.items():
        d = RES / f"mipmap-{name}"
        d.mkdir(parents=True, exist_ok=True)
        square(logo, round(48 * f), scale, rounded=True).save(d / "ic_launcher.png")
        adaptive = round(CANVAS * f)
        Image.new("RGB", (adaptive, adaptive), BG).save(d / "ic_launcher_background.png")
        adaptive_layer(logo, adaptive, scale).save(d / "ic_launcher_foreground.png")
        adaptive_layer(mono, adaptive, scale).save(d / "ic_launcher_monochrome.png")

    any_dpi = RES / "mipmap-anydpi-v26"
    any_dpi.mkdir(exist_ok=True)
    (any_dpi / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@mipmap/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
        '    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />\n'
        '</adaptive-icon>\n', encoding="utf-8")

    # iOS: square, opaque (App Store rejects alpha); iOS applies its own mask.
    for png in IOS.glob("Icon-App-*.png"):
        pt, mult = png.stem.removeprefix("Icon-App-").split("@")
        px = round(float(pt.split("x")[0]) * int(mult.rstrip("x")))
        square(logo, px, scale, rounded=False).convert("RGB").save(png)

    # Master for stores / docs.
    square(logo, 512, scale, rounded=False).convert("RGB").save(
        APP.parent / "docs" / "icon" / "dlcc-icon-512.png")


if __name__ == "__main__":
    main()
