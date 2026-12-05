import sys
from pathlib import Path

import numpy as np
import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from lcc.color import delta_e_2000, lab_to_srgb8, srgb8_to_lab  # noqa: E402

# Test pairs from Sharma, Wu & Dalal (2005), "The CIEDE2000 color-difference formula".
SHARMA = [
    ((50.0000, 2.6772, -79.7751), (50.0000, 0.0000, -82.7485), 2.0425),
    ((50.0000, 3.1571, -77.2803), (50.0000, 0.0000, -82.7485), 2.8615),
    ((50.0000, 2.8361, -74.0200), (50.0000, 0.0000, -82.7485), 3.4412),
    ((50.0000, 0.0000, 0.0000), (50.0000, -1.0000, 2.0000), 2.3669),
    ((50.0000, 2.5000, 0.0000), (73.0000, 25.0000, -18.0000), 27.1492),
    ((50.0000, 2.5000, 0.0000), (61.0000, -5.0000, 29.0000), 22.8977),
    ((50.0000, 2.5000, 0.0000), (56.0000, -27.0000, -3.0000), 31.9030),
    ((50.0000, 2.5000, 0.0000), (58.0000, 24.0000, 15.0000), 19.4535),
    ((50.0000, 2.5000, 0.0000), (50.0000, 3.1736, 0.5854), 1.0000),
    ((60.2574, -34.0099, 36.2677), (60.4626, -34.1751, 39.4387), 1.2644),
    ((63.0109, -31.0961, -5.8663), (62.8187, -29.7946, -4.0864), 1.2630),
]


@pytest.mark.parametrize("a,b,expected", SHARMA)
def test_ciede2000_sharma(a, b, expected):
    assert delta_e_2000(np.array(a), np.array(b)) == pytest.approx(expected, abs=1e-4)
    assert delta_e_2000(np.array(b), np.array(a)) == pytest.approx(expected, abs=1e-4)


def test_white_and_black():
    assert srgb8_to_lab(np.array([255, 255, 255])) == pytest.approx([100, 0, 0], abs=0.05)
    assert srgb8_to_lab(np.array([0, 0, 0])) == pytest.approx([0, 0, 0], abs=1e-6)


def test_roundtrip():
    rgb = np.array([[105, 122, 25], [29, 39, 21], [200, 10, 90]])
    assert np.abs(lab_to_srgb8(srgb8_to_lab(rgb)).astype(int) - rgb).max() <= 1
