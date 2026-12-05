"""Urea advice, exactly as printed on the BRRI/DAE "এলসিসি ব্যবহার নির্দেশিকা" card.

1. Transplanted: Boro from 21 days after transplanting, Aman from 15 days.
2. Direct seeded (sprouted seed): Aman from 15 days after sowing, Boro from 25 days.
   Both: every 10 days until booting (থোড়).
3. 10 healthy hills/plants from different parts of the field.
6. If 6 or more of the 10 readings are below 3.5 (transplanted) / 3.0 (direct seeded):
   urea per 33 decimal: Aman 7.5 kg, Boro 9 kg.
7. If no urea is needed on the measuring day, measure again after 5 days.
"""
from __future__ import annotations

from dataclasses import dataclass
from datetime import date, timedelta
from enum import Enum


class Season(str, Enum):
    AMAN = "aman"
    BORO = "boro"


class Method(str, Enum):
    TRANSPLANTED = "transplanted"  # রোপা
    DIRECT_SEEDED = "direct_seeded"  # বোনা (গজানো বীজ)


START_DAY = {
    (Method.TRANSPLANTED, Season.BORO): 21,
    (Method.TRANSPLANTED, Season.AMAN): 15,
    (Method.DIRECT_SEEDED, Season.AMAN): 15,
    (Method.DIRECT_SEEDED, Season.BORO): 25,
}
THRESHOLD = {Method.TRANSPLANTED: 3.5, Method.DIRECT_SEEDED: 3.0}
UREA_KG_PER_33_DECIMAL = {Season.AMAN: 7.5, Season.BORO: 9.0}
READINGS_PER_FIELD = 10
MIN_BELOW = 6
INTERVAL_DAYS = 10
RECHECK_DAYS = 5
VALID_READINGS = {2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0}


@dataclass(frozen=True)
class Field:
    season: Season
    method: Method
    planting_date: date  # transplanting date, or sowing date for direct seeded
    area_decimal: float  # শতাংশ
    booting_date: date | None = None  # থোড় এলে মাপা বন্ধ; unknown until the farmer marks it


@dataclass(frozen=True)
class Advice:
    status: str  # "too_early" | "stop_booting" | "apply_urea" | "no_urea"
    urea_kg: float
    below_count: int
    threshold: float
    next_measure: date | None
    days_after_planting: int


def first_measure_date(field: Field) -> date:
    return field.planting_date + timedelta(days=START_DAY[(field.method, field.season)])


def urea_kg(field: Field) -> float:
    return round(field.area_decimal / 33 * UREA_KG_PER_33_DECIMAL[field.season], 2)


def advise(field: Field, readings: list[float], today: date) -> Advice:
    dap = (today - field.planting_date).days
    thr = THRESHOLD[field.method]
    if field.booting_date is not None and today >= field.booting_date:
        return Advice("stop_booting", 0.0, 0, thr, None, dap)
    start = first_measure_date(field)
    if today < start:
        return Advice("too_early", 0.0, 0, thr, start, dap)
    if len(readings) != READINGS_PER_FIELD:
        raise ValueError(f"need exactly {READINGS_PER_FIELD} readings, got {len(readings)}")
    bad = [r for r in readings if float(r) not in VALID_READINGS]
    if bad:
        raise ValueError(f"readings must be on the 0.5 grid between 2 and 5: {bad}")
    below = sum(1 for r in readings if r < thr)
    if below >= MIN_BELOW:
        return Advice("apply_urea", urea_kg(field), below, thr, today + timedelta(days=INTERVAL_DAYS), dap)
    return Advice("no_urea", 0.0, below, thr, today + timedelta(days=RECHECK_DAYS), dap)
