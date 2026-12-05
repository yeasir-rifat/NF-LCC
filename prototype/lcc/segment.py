"""Find the leaf in a photo and extract one robust leaf color.

Phase-0 uses classical image processing; the Android app will replace
`leaf_mask` with a TFLite segmentation model trained on our own field photos.
"""
from __future__ import annotations

from dataclasses import dataclass

import cv2
import numpy as np

from .color import linear_to_lab, srgb_to_linear


@dataclass(frozen=True)
class LeafColor:
    lab: np.ndarray  # robust Lab of usable leaf pixels
    linear_rgb: np.ndarray  # mean linear RGB of the same pixels
    leaf_fraction: float  # leaf pixels / ROI pixels
    used_pixels: int
    glare_fraction: float
    dark_fraction: float
    sharpness: float  # variance of Laplacian inside the ROI
    ok: bool
    reason: str


def leaf_mask(rgb8: np.ndarray) -> np.ndarray:
    """Green-vegetation mask: excess-green on chromaticity + saturation, largest blob."""
    f = rgb8.astype(np.float32) + 1.0
    s = f.sum(axis=2)
    r, g, b = f[..., 0] / s, f[..., 1] / s, f[..., 2] / s
    exg = 2 * g - r - b
    hsv = cv2.cvtColor(rgb8, cv2.COLOR_RGB2HSV)
    hue, sat = hsv[..., 0], hsv[..., 1]
    m = (exg > 0.05) & (hue >= 20) & (hue <= 90) & (sat > 40)
    m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
    n, labels, stats, _ = cv2.connectedComponentsWithStats(m, connectivity=8)
    if n <= 1:
        return np.zeros(m.shape, bool)
    biggest = 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA]))
    out = labels == biggest
    # Erode so leaf edges (mixed with background) are not used.
    return cv2.erode(out.astype(np.uint8), np.ones((7, 7), np.uint8)).astype(bool)


def extract_leaf_color(
    rgb8: np.ndarray,
    roi: tuple[int, int, int, int] | None = None,
    ccm: np.ndarray | None = None,
    use_segmentation: bool = True,
) -> LeafColor:
    """roi = (x, y, w, h) guide frame; ccm = 3x3 phone color-correction matrix (linear RGB)."""
    if roi is not None:
        x, y, w, h = roi
        rgb8 = rgb8[y : y + h, x : x + w]
    gray = cv2.cvtColor(rgb8, cv2.COLOR_RGB2GRAY)
    sharpness = float(cv2.Laplacian(gray, cv2.CV_64F).var())

    mask = leaf_mask(rgb8) if use_segmentation else np.ones(gray.shape, bool)
    leaf_fraction = float(mask.mean())

    hsv = cv2.cvtColor(rgb8, cv2.COLOR_RGB2HSV)
    v, s = hsv[..., 2].astype(int), hsv[..., 1].astype(int)
    glare = (v > 235) | ((v > 200) & (s < 50))  # specular highlight / blown out
    dark = v < 25  # deep shadow / underexposed
    n_leaf = max(int(mask.sum()), 1)
    glare_fraction = float((glare & mask).sum() / n_leaf)
    dark_fraction = float((dark & mask).sum() / n_leaf)

    usable = mask & ~glare & ~dark
    px = rgb8[usable].astype(np.float64) / 255.0
    if len(px) < 200:
        return LeafColor(np.full(3, np.nan), np.full(3, np.nan), leaf_fraction, len(px),
                         glare_fraction, dark_fraction, sharpness, False, "no_leaf_found")

    lin = srgb_to_linear(px)
    if ccm is not None:
        lin = np.clip(lin @ np.asarray(ccm).T, 0, 1)
    lab = linear_to_lab(lin)
    # Trim the brightest/darkest L* (midrib, veins, local shadow) and keep the middle body.
    lo, hi = np.percentile(lab[:, 0], [20, 80])
    keep = (lab[:, 0] >= lo) & (lab[:, 0] <= hi)
    lab_k, lin_k = lab[keep], lin[keep]

    reason = "ok"
    if leaf_fraction < 0.15:
        reason = "leaf_too_small"
    elif glare_fraction > 0.25:
        reason = "too_much_glare"
    elif dark_fraction > 0.25:
        reason = "too_dark"
    elif sharpness < 20:
        reason = "blurry"
    return LeafColor(
        lab=np.median(lab_k, axis=0),
        linear_rgb=lin_k.mean(axis=0),
        leaf_fraction=leaf_fraction,
        used_pixels=int(keep.sum()),
        glare_fraction=glare_fraction,
        dark_fraction=dark_fraction,
        sharpness=sharpness,
        ok=reason == "ok",
        reason=reason,
    )
