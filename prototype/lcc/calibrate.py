"""Per-phone-model color calibration.

The farmer carries no card, so calibration is done once per phone model by the
project team: photograph targets of known color (the real LCC patches measured
with a colorimeter, or a ColorChecker) with the app's fixed camera settings, then
fit a 3x3 color-correction matrix (CCM) in linear RGB. The app ships one CCM per
phone model.
"""
from __future__ import annotations

import json
from pathlib import Path

import numpy as np

from .color import lab_to_linear


def fit_ccm(measured_linear: np.ndarray, target_lab: np.ndarray) -> np.ndarray:
    """Least-squares 3x3 M so that measured_linear @ M.T ≈ target linear RGB."""
    X = np.asarray(measured_linear, dtype=float)
    Y = lab_to_linear(np.asarray(target_lab, dtype=float))
    if len(X) < 3:
        raise ValueError("need at least 3 color patches")
    M, *_ = np.linalg.lstsq(X, Y, rcond=None)
    return M.T


def save_ccm(path: str | Path, ccm: np.ndarray, phone_model: str, mode: str) -> None:
    Path(path).write_text(
        json.dumps({"phone_model": phone_model, "mode": mode, "ccm": np.asarray(ccm).round(6).tolist()}, indent=2),
        encoding="utf-8",
    )


def load_ccm(path: str | Path) -> np.ndarray:
    return np.array(json.loads(Path(path).read_text(encoding="utf-8"))["ccm"], dtype=float)
