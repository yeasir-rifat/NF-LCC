import sys
from datetime import date
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from lcc.decision import Field, Method, Season, advise, first_measure_date, urea_kg  # noqa: E402

D0 = date(2026, 1, 1)


@pytest.mark.parametrize(
    "method,season,days",
    [
        (Method.TRANSPLANTED, Season.BORO, 21),
        (Method.TRANSPLANTED, Season.AMAN, 15),
        (Method.DIRECT_SEEDED, Season.AMAN, 15),
        (Method.DIRECT_SEEDED, Season.BORO, 25),
    ],
)
def test_start_days_match_card(method, season, days):
    assert (first_measure_date(Field(season, method, D0, 33)) - D0).days == days


def test_urea_rates_per_33_decimal():
    assert urea_kg(Field(Season.AMAN, Method.TRANSPLANTED, D0, 33)) == 7.5
    assert urea_kg(Field(Season.BORO, Method.TRANSPLANTED, D0, 33)) == 9.0
    assert urea_kg(Field(Season.BORO, Method.TRANSPLANTED, D0, 66)) == 18.0


def test_transplanted_six_below_3_5_needs_urea():
    f = Field(Season.BORO, Method.TRANSPLANTED, D0, 33)
    a = advise(f, [3.0] * 6 + [4.0] * 4, date(2026, 2, 1))
    assert a.status == "apply_urea" and a.urea_kg == 9.0 and a.below_count == 6
    assert (a.next_measure - date(2026, 2, 1)).days == 10


def test_five_below_is_not_enough_and_recheck_in_5_days():
    f = Field(Season.AMAN, Method.TRANSPLANTED, D0, 33)
    a = advise(f, [3.0] * 5 + [4.0] * 5, date(2026, 2, 1))
    assert a.status == "no_urea" and a.urea_kg == 0
    assert (a.next_measure - date(2026, 2, 1)).days == 5


def test_exactly_threshold_is_not_below():
    f = Field(Season.AMAN, Method.TRANSPLANTED, D0, 33)
    assert advise(f, [3.5] * 10, date(2026, 2, 1)).status == "no_urea"


def test_direct_seeded_threshold_is_3():
    f = Field(Season.AMAN, Method.DIRECT_SEEDED, D0, 33)
    assert advise(f, [3.0] * 10, date(2026, 2, 1)).status == "no_urea"
    assert advise(f, [2.5] * 6 + [3.0] * 4, date(2026, 2, 1)).status == "apply_urea"


def test_too_early_and_booting():
    f = Field(Season.BORO, Method.TRANSPLANTED, D0, 33, booting_date=date(2026, 3, 1))
    early = advise(f, [], date(2026, 1, 10))
    assert early.status == "too_early" and early.next_measure == date(2026, 1, 22)
    assert advise(f, [], date(2026, 3, 2)).status == "stop_booting"


def test_invalid_readings_rejected():
    f = Field(Season.BORO, Method.TRANSPLANTED, D0, 33)
    with pytest.raises(ValueError):
        advise(f, [3.0] * 9, date(2026, 2, 1))
    with pytest.raises(ValueError):
        advise(f, [3.2] * 10, date(2026, 2, 1))
