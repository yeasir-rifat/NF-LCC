import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from lcc.calibrate import fit_ccm  # noqa: E402
from lcc.color import lab_to_linear, lab_to_srgb8  # noqa: E402
from lcc.match import match_lcc, median_of_frames  # noqa: E402
from lcc.presets import load_presets  # noqa: E402
from lcc.segment import extract_leaf_color  # noqa: E402

PRESETS = load_presets()


def test_presets_are_marked_placeholder():
    assert PRESETS.is_placeholder
    assert list(PRESETS.values) == [2, 2.5, 3, 3.5, 4, 4.5, 5]
    assert np.all(np.diff(PRESETS.labs[:, 0]) < 0)  # darker as LCC rises


def test_each_preset_matches_itself():
    for v, lab in zip(PRESETS.values, PRESETS.labs):
        m = match_lcc(lab, PRESETS)
        assert m.lcc == v and m.ok and m.delta_e < 1e-6


def _leaf_photo(lcc: float, seed=0) -> np.ndarray:
    """Synthetic photo: a leaf-colored band with noise and a lighter midrib on soil background."""
    rng = np.random.default_rng(seed)
    img = np.full((240, 320, 3), (120, 95, 70), np.uint8)  # brown soil
    lab = PRESETS.labs[list(PRESETS.values).index(lcc)]
    leaf = lab_to_srgb8(lab).astype(int)
    band = np.clip(leaf + rng.normal(0, 3, (120, 320, 3)), 0, 255)
    band[56:64] = np.clip(band[56:64] + 40, 0, 255)  # midrib
    img[60:180] = band.astype(np.uint8)
    return img


def test_synthetic_leaf_recovers_lcc():
    for v in [2.0, 3.0, 3.5, 4.0]:
        leaf = extract_leaf_color(_leaf_photo(v))
        assert leaf.leaf_fraction > 0.3
        m = match_lcc(leaf.lab, PRESETS)
        assert m.lcc == v, (v, m)


def test_no_leaf_is_rejected():
    soil = np.full((240, 320, 3), (120, 95, 70), np.uint8)
    assert extract_leaf_color(soil).reason == "no_leaf_found"


def test_ccm_fit_recovers_known_matrix():
    true = np.array([[1.1, 0.05, 0.0], [0.02, 0.9, 0.03], [0.0, 0.1, 1.2]])
    target = PRESETS.labs
    measured = lab_to_linear(target) @ np.linalg.inv(true).T
    assert np.allclose(fit_ccm(measured, target), true, atol=1e-6)


def test_median_of_frames():
    assert median_of_frames([3.0, 3.5, 3.0, 4.0, 3.5]) == 3.5
    assert median_of_frames([3.0, 3.0, 3.0, 3.5, 5.0]) == 3.0
