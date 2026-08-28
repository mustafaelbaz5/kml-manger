"""Phase 7 — Geometry Fix (compute-only; applying/exporting happens in
Flutter's EditSession + the export endpoint, per the architecture agreed
with the user).

For each gap/overlap issue between two polygons, proposes a corrected pair
of boundaries that removes the gap/overlap by snapping each polygon's
vertices that lie within the threshold distance of the other polygon onto
their shared midline. This is intentionally a conservative, explainable
correction — not a full parcel-adjustment solver — appropriate for the
"small, mechanical" auto-fix case described in PLAN.md Phase 7.

Self-intersections, invalid geometry, and near-duplicates are not
auto-fixable this way and are excluded from previews (they always require
manual redrawing, which is out of this app's scope).
"""

from __future__ import annotations

from dataclasses import dataclass

from shapely.geometry import Polygon

from app.services.geo_projection import to_degrees, to_meters
from app.services.geometry_qc import GeometryIssue


@dataclass
class GeometryFixPreview:
    issue: GeometryIssue
    before: dict[int, list[list[tuple[float, float]]]]
    after: dict[int, list[list[tuple[float, float]]]]
    is_fixable: bool


def _to_polygon(coordinates: list[list[tuple[float, float]]]) -> Polygon:
    outer = coordinates[0]
    holes = coordinates[1:] if len(coordinates) > 1 else None
    return Polygon(outer, holes)


def compute_fix_preview(
    issue: GeometryIssue,
    coordinates_by_index: dict[int, list[list[tuple[float, float]]]],
    gap_threshold_meters: float,
) -> GeometryFixPreview:
    if issue.kind not in ("gap", "overlap") or len(issue.placemark_indices) != 2:
        return GeometryFixPreview(
            issue=issue,
            before={i: coordinates_by_index[i] for i in issue.placemark_indices},
            after={i: coordinates_by_index[i] for i in issue.placemark_indices},
            is_fixable=False,
        )

    index_a, index_b = issue.placemark_indices
    coords_a = coordinates_by_index[index_a]
    coords_b = coordinates_by_index[index_b]

    poly_a = _to_polygon(coords_a)
    poly_b = _to_polygon(coords_b)
    mean_lat = (poly_a.centroid.y + poly_b.centroid.y) / 2

    snap_distance = max(gap_threshold_meters, 0.01) * 3

    fixed_a = _snap_polygon_toward(coords_a, coords_b, mean_lat, snap_distance)
    fixed_b = _snap_polygon_toward(coords_b, coords_a, mean_lat, snap_distance)

    return GeometryFixPreview(
        issue=issue,
        before={index_a: coords_a, index_b: coords_b},
        after={index_a: fixed_a, index_b: fixed_b},
        is_fixable=True,
    )


def _snap_polygon_toward(
    coords: list[list[tuple[float, float]]],
    other_coords: list[list[tuple[float, float]]],
    mean_lat: float,
    snap_distance_meters: float,
) -> list[list[tuple[float, float]]]:
    other_points_m = [
        to_meters(lon, lat, mean_lat) for lon, lat in other_coords[0]
    ]

    fixed_rings = []
    for ring in coords:
        fixed_ring = []
        for lon, lat in ring:
            point_m = to_meters(lon, lat, mean_lat)
            nearest, distance = _nearest_point(point_m, other_points_m)
            if distance <= snap_distance_meters:
                midpoint_m = ((point_m[0] + nearest[0]) / 2, (point_m[1] + nearest[1]) / 2)
                fixed_ring.append(to_degrees(*midpoint_m, mean_lat))
            else:
                fixed_ring.append((lon, lat))
        fixed_rings.append(fixed_ring)
    return fixed_rings


def _nearest_point(
    point: tuple[float, float], candidates: list[tuple[float, float]]
) -> tuple[tuple[float, float], float]:
    best = candidates[0]
    best_dist = _distance(point, best)
    for candidate in candidates[1:]:
        dist = _distance(point, candidate)
        if dist < best_dist:
            best, best_dist = candidate, dist
    return best, best_dist


def _distance(a: tuple[float, float], b: tuple[float, float]) -> float:
    return ((a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2) ** 0.5
