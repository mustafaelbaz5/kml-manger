from __future__ import annotations

from app.services.geometry_metrics import compute_geometry_metrics


def test_none_when_no_coordinates():
    assert compute_geometry_metrics(None) is None
    assert compute_geometry_metrics([]) is None


def test_square_parcel_metrics():
    # ~111m x ~111m square near the equator -> ~0.001 deg per side
    ring = [
        (31.0, 0.0),
        (31.001, 0.0),
        (31.001, 0.001),
        (31.0, 0.001),
        (31.0, 0.0),
    ]
    metrics = compute_geometry_metrics([ring])

    assert metrics["point_count"] == 5
    assert metrics["is_valid"] is True
    assert metrics["bounding_box"] == {
        "min_lon": 31.0,
        "min_lat": 0.0,
        "max_lon": 31.001,
        "max_lat": 0.001,
    }
    # ~111.32m per 0.001 degree at the equator -> area ~ 12392 m^2
    assert 12000 < metrics["area_square_meters"] < 12800
