"""Built-in LCC reference colors (CIELAB, D65) that leaf colors are matched against."""
from __future__ import annotations

import json
from dataclasses import dataclass
from pathlib import Path

import numpy as np

DEFAULT_PRESETS = Path(__file__).resolve().parent.parent / "presets" / "lcc_presets.json"


@dataclass(frozen=True)
class Presets:
    values: np.ndarray  # (n,) LCC values ascending: 2, 2.5, ..., 5
    labs: np.ndarray  # (n, 3)
    status: str

    @property
    def is_placeholder(self) -> bool:
        return self.status.upper().startswith("PLACEHOLDER")


def load_presets(path: str | Path = DEFAULT_PRESETS) -> Presets:
    data = json.loads(Path(path).read_text(encoding="utf-8"))
    levels = sorted(data["levels"], key=lambda d: d["lcc"])
    return Presets(
        values=np.array([d["lcc"] for d in levels], dtype=float),
        labs=np.array([d["lab"] for d in levels], dtype=float),
        status=data.get("status", ""),
    )
