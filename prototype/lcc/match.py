"""Match a measured leaf color (Lab) to the nearest built-in LCC level with CIEDE2000."""
from __future__ import annotations

from dataclasses import dataclass

import numpy as np

from .color import delta_e_2000
from .presets import Presets

# A leaf farther than this (ΔE00) from every LCC level is not trusted -> rescan.
MAX_DELTA_E = 12.0
# If the two nearest levels are almost equally close, the reading is ambiguous.
MIN_MARGIN = 0.5


@dataclass(frozen=True)
class Match:
    lcc: float
    delta_e: float  # ΔE00 to the chosen level
    margin: float  # ΔE00(second best) - ΔE00(best)
    distances: dict[float, float]
    ok: bool
    reason: str


def match_lcc(lab: np.ndarray, presets: Presets, kL: float = 1.0) -> Match:
    """kL > 1 down-weights lightness (useful when exposure is not controlled)."""
    d = delta_e_2000(np.asarray(lab, dtype=float)[None, :], presets.labs, kL=kL)
    order = np.argsort(d)
    best, second = order[0], order[1]
    de, margin = float(d[best]), float(d[second] - d[best])
    if de > MAX_DELTA_E:
        ok, reason = False, "too_far_from_chart"
    elif margin < MIN_MARGIN and abs(presets.values[best] - presets.values[second]) > 0.5:
        ok, reason = False, "ambiguous"
    else:
        ok, reason = True, "ok"
    return Match(
        lcc=float(presets.values[best]),
        delta_e=de,
        margin=margin,
        distances={float(v): round(float(x), 3) for v, x in zip(presets.values, d)},
        ok=ok,
        reason=reason,
    )


def median_of_frames(values: list[float]) -> float:
    """Median LCC of the burst frames, snapped to the 0.5 grid (upper median on ties)."""
    v = sorted(values)
    m = v[len(v) // 2]
    return round(m * 2) / 2
