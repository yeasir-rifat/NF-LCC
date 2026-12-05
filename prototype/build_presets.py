"""Build presets/lcc_presets.json from a flat, evenly lit image of an IRRI LCC.

Default: the IRRI Rice Knowledge Bank image docs/lcc-card/irri/leaf-color-chart-device.jpg.
Web JPEG colors are NOT colorimetric, so the output is marked PLACEHOLDER.
Replace with colorimeter/spectrophotometer readings (D65, d:8 SCI) of a real chart.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from lcc.color import lab_to_srgb8, srgb8_to_lab  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
IRRI_IMAGE = ROOT / "docs" / "lcc-card" / "irri" / "leaf-color-chart-device.jpg"
IRRI_URL = "http://www.knowledgebank.irri.org/images/stories/leaf-color-chart-device.jpg"
# Patch boxes (x0, x1) in the 640x323 IRRI image; rows 6..248. Found from the saturation profile.
IRRI_BOXES = {2: (44, 161), 3: (186, 304), 4: (330, 448), 5: (475, 593)}
ROWS, INSET = (6, 248), 15


def build(image: Path, boxes=IRRI_BOXES) -> dict:
    rgb = cv2.cvtColor(cv2.imread(str(image)), cv2.COLOR_BGR2RGB)
    y0, y1 = ROWS
    patches = {}
    for v, (x0, x1) in boxes.items():
        px = rgb[y0 + INSET : y1 - INSET, x0 + INSET : x1 - INSET].reshape(-1, 3)
        # Patches are ribbed: median in Lab ignores the bright/dark rib lines.
        patches[v] = np.median(srgb8_to_lab(px), axis=0)
    levels = []
    for v in [2, 2.5, 3, 3.5, 4, 4.5, 5]:
        if v in patches:
            lab, src = patches[v], "irri_image_patch"
        else:  # between two panels -> Lab midpoint (card rule 5: average of two values)
            lab, src = (patches[int(v - 0.5)] + patches[int(v + 0.5)]) / 2, "lab_midpoint"
        levels.append({
            "lcc": v,
            "lab": [round(float(x), 2) for x in lab],
            "srgb_hex": "#%02X%02X%02X" % tuple(int(c) for c in lab_to_srgb8(lab)),
            "source": src,
        })
    return {
        "status": "PLACEHOLDER - not for fertilizer advice",
        "note": "Derived from an IRRI Rice Knowledge Bank web JPEG. Web image colors are not colorimetric. "
        "Replace with colorimeter/spectrophotometer measurements of a physical IRRI LCC (D65, d:8 SCI).",
        "source_image": str(image.relative_to(ROOT)).replace("\\", "/") if image.is_relative_to(ROOT) else str(image),
        "source_url": IRRI_URL,
        "illuminant": "D65 (image assumed sRGB)",
        "levels": levels,
    }


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--image", type=Path, default=IRRI_IMAGE)
    ap.add_argument("--out", type=Path, default=Path(__file__).resolve().parent / "presets" / "lcc_presets.json")
    a = ap.parse_args()
    data = build(a.image)
    a.out.write_text(json.dumps(data, indent=2), encoding="utf-8")
    for lv in data["levels"]:
        print(lv["lcc"], lv["lab"], lv["srgb_hex"], lv["source"])
