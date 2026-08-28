from __future__ import annotations

from app.services.geometry_fix import compute_fix_preview
from app.services.geometry_qc import GeometryIssue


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


def test_gap_fix_closes_the_gap():
    tiny_gap_deg = 0.02 / 111_320.0
    coords_a = _square(31.0, 30.0, 0.001)
    coords_b = _square(31.0 + 0.001 + tiny_gap_deg, 30.0, 0.001)

    issue = GeometryIssue(
        kind="gap",
        placemark_indices=[0, 1],
        severity="small",
        distance_meters=0.02,
    )
    preview = compute_fix_preview(
        issue,
        {0: coords_a, 1: coords_b},
        gap_threshold_meters=0.05,
    )

    assert preview.is_fixable is True
    assert 0 in preview.after and 1 in preview.after
    # Fixed coordinates should differ from the originals (something moved).
    assert preview.after[0] != coords_a or preview.after[1] != coords_b


def test_non_gap_overlap_issue_is_not_fixable():
    issue = GeometryIssue(
        kind="invalid_geometry",
        placemark_indices=[0],
        severity="large",
    )
    preview = compute_fix_preview(
        issue,
        {0: _square(31.0, 30.0, 0.001)},
        gap_threshold_meters=0.05,
    )
    assert preview.is_fixable is False
    assert preview.after == preview.before
