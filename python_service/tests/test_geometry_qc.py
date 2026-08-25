from __future__ import annotations

from app.services.geometry_qc import detect_geometry_issues


def _square(x0: float, y0: float, size: float) -> list[list[tuple[float, float]]]:
    return [
        [
            (x0, y0),
            (x0 + size, y0),
            (x0 + size, y0 + size),
            (x0, y0 + size),
            (x0, y0),
        ]
    ]


def test_no_issues_for_well_separated_polygons():
    placemarks = [
        {"index": 0, "coordinates": _square(31.0, 30.0, 0.001)},
        {"index": 1, "coordinates": _square(31.1, 30.1, 0.001)},
    ]
    issues = detect_geometry_issues(
        placemarks, gap_threshold_meters=0.05, overlap_threshold_square_meters=1.0
    )
    assert issues == []


def test_detects_overlap():
    placemarks = [
        {"index": 0, "coordinates": _square(31.0, 30.0, 0.001)},
        {"index": 1, "coordinates": _square(31.0005, 30.0, 0.001)},
    ]
    issues = detect_geometry_issues(
        placemarks, gap_threshold_meters=0.05, overlap_threshold_square_meters=1.0
    )
    overlap_issues = [i for i in issues if i.kind == "overlap"]
    assert len(overlap_issues) == 1
    assert overlap_issues[0].placemark_indices == [0, 1]
    assert overlap_issues[0].area_square_meters > 0


def test_detects_small_gap():
    # ~0.02m gap between two squares (well under the 0.05m threshold)
    tiny_gap_deg = 0.02 / 111_320.0
    placemarks = [
        {"index": 0, "coordinates": _square(31.0, 30.0, 0.001)},
        {
            "index": 1,
            "coordinates": _square(31.0 + 0.001 + tiny_gap_deg, 30.0, 0.001),
        },
    ]
    issues = detect_geometry_issues(
        placemarks, gap_threshold_meters=0.05, overlap_threshold_square_meters=1.0
    )
    gap_issues = [i for i in issues if i.kind == "gap"]
    assert len(gap_issues) == 1
    assert gap_issues[0].severity == "small"


def test_detects_invalid_geometry():
    # Self-intersecting bowtie shape
    bowtie = [
        [
            (31.0, 30.0),
            (31.001, 30.001),
            (31.001, 30.0),
            (31.0, 30.001),
            (31.0, 30.0),
        ]
    ]
    placemarks = [{"index": 0, "coordinates": bowtie}]
    issues = detect_geometry_issues(
        placemarks, gap_threshold_meters=0.05, overlap_threshold_square_meters=1.0
    )
    assert len(issues) == 1
    assert issues[0].kind in ("invalid_geometry", "self_intersection")


def test_detects_near_duplicate():
    placemarks = [
        {"index": 0, "coordinates": _square(31.0, 30.0, 0.001)},
        {"index": 1, "coordinates": _square(31.0, 30.0, 0.001)},
    ]
    issues = detect_geometry_issues(
        placemarks, gap_threshold_meters=0.05, overlap_threshold_square_meters=1.0
    )
    duplicate_issues = [i for i in issues if i.kind == "near_duplicate"]
    assert len(duplicate_issues) == 1
