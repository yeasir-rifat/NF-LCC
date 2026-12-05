"""Measure the LCC value of a leaf photo.

    python measure.py leaf.jpg [--roi x,y,w,h] [--contact] [--ccm phone.json] [--debug out.png]

--contact : contact mode (leaf pressed over camera + flash); the whole frame is leaf.
--ccm     : per-phone-model color calibration (see lcc/calibrate.py).
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from lcc.calibrate import load_ccm  # noqa: E402
from lcc.match import match_lcc  # noqa: E402
from lcc.presets import DEFAULT_PRESETS, load_presets  # noqa: E402
from lcc.segment import extract_leaf_color, leaf_mask  # noqa: E402


def measure(path: str, roi=None, contact=False, ccm_path=None, presets_path=DEFAULT_PRESETS) -> dict:
    bgr = cv2.imread(str(path))
    if bgr is None:
        raise FileNotFoundError(path)
    rgb = cv2.cvtColor(bgr, cv2.COLOR_BGR2RGB)
    ccm = load_ccm(ccm_path) if ccm_path else None
    if contact and roi is None:  # central 50% of the frame
        h, w = rgb.shape[:2]
        roi = (w // 4, h // 4, w // 2, h // 2)
    leaf = extract_leaf_color(rgb, roi=roi, ccm=ccm, use_segmentation=not contact)
    presets = load_presets(presets_path)
    out = {
        "image": str(path),
        "mode": "contact" if contact else "camera",
        "leaf": {
            "ok": leaf.ok,
            "reason": leaf.reason,
            "lab": None if not np.isfinite(leaf.lab).all() else [round(float(x), 2) for x in leaf.lab],
            "leaf_fraction": round(leaf.leaf_fraction, 3),
            "glare_fraction": round(leaf.glare_fraction, 3),
            "dark_fraction": round(leaf.dark_fraction, 3),
            "sharpness": round(leaf.sharpness, 1),
        },
        "presets_placeholder": presets.is_placeholder,
    }
    if np.isfinite(leaf.lab).all():
        m = match_lcc(leaf.lab, presets, kL=1.0 if (contact or ccm is not None) else 2.0)
        out["lcc"] = m.lcc
        out["delta_e"] = round(m.delta_e, 2)
        out["margin"] = round(m.margin, 2)
        out["match_ok"] = m.ok
        out["match_reason"] = m.reason
        out["distances"] = m.distances
    out["ok"] = bool(leaf.ok and out.get("match_ok", False))
    return out


def save_debug(path_in: str, path_out: str, roi=None) -> None:
    bgr = cv2.imread(str(path_in))
    rgb = cv2.cvtColor(bgr, cv2.COLOR_BGR2RGB)
    x, y, w, h = roi or (0, 0, rgb.shape[1], rgb.shape[0])
    mask = leaf_mask(rgb[y : y + h, x : x + w])
    over = bgr.copy()
    sub = over[y : y + h, x : x + w]
    contours, _ = cv2.findContours(mask.astype(np.uint8), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    cv2.drawContours(sub, contours, -1, (0, 255, 0), 2)
    cv2.imwrite(str(path_out), over)


def _roi(s: str):
    return tuple(int(v) for v in s.split(","))


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("image")
    ap.add_argument("--roi", type=_roi)
    ap.add_argument("--contact", action="store_true")
    ap.add_argument("--ccm")
    ap.add_argument("--presets", default=str(DEFAULT_PRESETS))
    ap.add_argument("--debug")
    a = ap.parse_args()
    result = measure(a.image, a.roi, a.contact, a.ccm, a.presets)
    if a.debug:
        save_debug(a.image, a.debug, a.roi)
    print(json.dumps(result, ensure_ascii=False, indent=2))
