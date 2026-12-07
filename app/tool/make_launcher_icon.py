"""Generate the DLCC launcher icons for Android and iOS.

Design: four vertical strips in LCC greens (light -> dark, like the leaf
color chart) with "DLCC" on a dark band across the middle.

Run from the repo root (needs Pillow):
    python app/tool/make_launcher_icon.py
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

APP = Path(__file__).resolve().parents[1]
FONT = APP / "assets" / "fonts" / "inter_bold.ttf"
RES = APP / "android" / "app" / "src" / "main" / "res"
IOS = APP / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"

# Same greens as the design preview: LCC chart, light -> dark.
STRIPS = ["#C9DE6A", "#8DB83C", "#4E8A2A", "#245A1E"]
BAND = "#0F2A1C"  # app background green (theme.dart bgTop/bgBottom range)
TEXT = "#F4F1E8"  # AppColors.text

# Everything is laid out on Android's adaptive-icon canvas: 108 x 108 units,
# of which the centre 72 are visible and the centre 66 are always safe.
CANVAS = 108
BAND_H = 30
TEXT_W = 54  # inside the 66-unit safe zone
SS = 4  # supersampling factor


def _font_for_width(px_width: float) -> ImageFont.FreeTypeFont:
    size = 10
    while True:
        f = ImageFont.truetype(str(FONT), size + 1)
        if f.getlength("DLCC") > px_width:
            return ImageFont.truetype(str(FONT), size)
        size += 1


def draw_strips(img: Image.Image, scale: float) -> None:
    # Equal strips across the visible centre 72 units; the outer two run on
    # to the canvas edge so launcher masks never show a gap.
    d = ImageDraw.Draw(img)
    left, w = (CANVAS - 72) / 2, 72 / len(STRIPS)
    for i, c in enumerate(STRIPS):
        x0 = 0 if i == 0 else round((left + i * w) * scale)
        x1 = img.width if i == len(STRIPS) - 1 else round((left + (i + 1) * w) * scale)
        d.rectangle([x0, 0, x1, img.height], fill=c)


def draw_band_and_text(img: Image.Image, scale: float, band: bool = True,
                       text_color: str = TEXT) -> None:
    d = ImageDraw.Draw(img)
    mid = CANVAS / 2 * scale
    if band:
        h = BAND_H / 2 * scale
        d.rectangle([0, round(mid - h), img.width, round(mid + h)], fill=BAND)
    font = _font_for_width(TEXT_W * scale)
    l, t, r, b = d.textbbox((0, 0), "DLCC", font=font)
    x = (img.width - (r - l)) / 2 - l
    y = mid - (b - t) / 2 - t
    d.text((x, y), "DLCC", font=font, fill=text_color)


def layer(px: int, *, strips=False, band=False, text=False,
          text_color=TEXT) -> Image.Image:
    """Render a full 108-unit canvas at px x px."""
    big = px * SS
    scale = big / CANVAS
    img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    if strips:
        draw_strips(img, scale)
    if text:
        draw_band_and_text(img, scale, band=band, text_color=text_color)
    return img.resize((px, px), Image.LANCZOS)


def full_icon(px: int, *, rounded: bool) -> Image.Image:
    """Flat square icon (legacy Android, iOS): the visible centre 72 units."""
    big_canvas = round(px * CANVAS / 72)
    full = layer(big_canvas * 1, strips=True, band=True, text=True)
    off = (big_canvas - px) // 2
    img = full.crop((off, off, off + px, off + px))
    if rounded:
        mask = Image.new("L", (px * SS, px * SS), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            [0, 0, px * SS - 1, px * SS - 1], radius=px * SS * 0.22, fill=255)
        img.putalpha(mask.resize((px, px), Image.LANCZOS))
    return img


def main() -> None:
    densities = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
    for name, f in densities.items():
        d = RES / f"mipmap-{name}"
        d.mkdir(parents=True, exist_ok=True)
        full_icon(round(48 * f), rounded=True).save(d / "ic_launcher.png")
        adaptive = round(108 * f)
        layer(adaptive, strips=True).save(d / "ic_launcher_background.png")
        layer(adaptive, band=True, text=True).save(d / "ic_launcher_foreground.png")
        layer(adaptive, text=True, text_color="#FFFFFF").save(
            d / "ic_launcher_monochrome.png")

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
        full_icon(px, rounded=False).convert("RGB").save(png)

    # Master for stores / docs.
    full_icon(512, rounded=False).convert("RGB").save(
        APP.parent / "docs" / "icon" / "dlcc-icon-512.png")


if __name__ == "__main__":
    (APP.parent / "docs" / "icon").mkdir(parents=True, exist_ok=True)
    main()
