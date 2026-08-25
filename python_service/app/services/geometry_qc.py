"""Phase 6 — Geometry QC (detection only, per PLAN.md).

Detects, but never fixes:
  - invalid / self-intersecting / unclosed geometry (per-polygon)
  - gaps between adjacent polygons (small sliver distances)
  - overlaps between polygons
  - near-duplicate polygons (near-identical footprints)

Every distance/area-based issue is classified against a configurable
threshold (small vs large) — actual correction is out of scope (Phase 7).

Uses an STRtree spatial index so the pairwise checks stay tractable on
real-world files with 1,000+ placemarks instead of an O(n^2) full scan.
"""

from __future__ import annotations

from dataclasses import dataclass

from shapely.geometry import Polygon
from shapely.strtree import STRtree

# Meters-per-degree approximation is fine here — same equirectangular
# assumption already used in geometry_metrics.py for small parcels.
_METERS_PER_DEGREE_LAT = 111_320.0


@dataclass
class GeometryIssue:
    kind: str  # invalid_geometry | self_intersection | gap | overlap | near_duplicate
    placemark_indices: list[int]
    severity: str  # small | large
    distance_meters: float | None = None
    area_square_meters: float | None = None


def _to_polygon(coordinates: list[list[tuple[float, float]]] | None) -> Polygon | None:
    if not coordinates:
        return None
    try:
        outer = coordinates[0]
        holes = coordinates[1:] if len(coordinates) > 1 else None
        polygon = Polygon(outer, holes)
        return polygon if not polygon.is_empty else None
    except Exception:
        return None


def _meters_per_degree_lon(lat: float) -> float:
    import math

    return _METERS_PER_DEGREE_LAT * max(math.cos(math.radians(lat)), 0.01)


def _project_to_meters(polygon: Polygon, mean_lat: float) -> Polygon:
    from shapely.affinity import affine_transform

    lon_scale = _meters_per_degree_lon(mean_lat)
    lat_scale = _METERS_PER_DEGREE_LAT
    return affine_transform(polygon, [lon_scale, 0, 0, lat_scale, 0, 0])


def detect_geometry_issues(
    placemarks: list[dict],
    gap_threshold_meters: float,
    overlap_threshold_square_meters: float,
    near_duplicate_iou_threshold: float = 0.98,
) -> list[GeometryIssue]:
    issues: list[GeometryIssue] = []

    polygons: dict[int, Polygon] = {}
    for p in placemarks:
        index = p["index"]
        polygon = _to_polygon(p.get("coordinates"))
        if polygon is None:
            continue

        if not polygon.is_valid:
            issues.append(
                GeometryIssue(
                    kind="invalid_geometry",
                    placemark_indices=[index],
                    severity="large",
                )
            )
            continue

        if not polygon.exterior.is_ring or not polygon.exterior.is_simple:
            issues.append(
                GeometryIssue(
                    kind="self_intersection",
                    placemark_indices=[index],
                    severity="large",
                )
            )
            continue

        polygons[index] = polygon

    if len(polygons) < 2:
        return issues

    indices = list(polygons.keys())
    geoms = [polygons[i] for i in indices]
    tree = STRtree(geoms)

    checked_pairs: set[tuple[int, int]] = set()
    for local_i, geom in enumerate(geoms):
        index_a = indices[local_i]
        candidate_positions = tree.query(geom.buffer(_buffer_degrees(gap_threshold_meters)))

        for local_j in candidate_positions:
            index_b = indices[local_j]
            if index_b == index_a:
                continue
            pair = (min(index_a, index_b), max(index_a, index_b))
            if pair in checked_pairs:
                continue
            checked_pairs.add(pair)

            issue = _check_pair(
                polygons[pair[0]],
                polygons[pair[1]],
                pair,
                gap_threshold_meters,
                overlap_threshold_square_meters,
                near_duplicate_iou_threshold,
            )
            if issue is not None:
                issues.append(issue)

    return issues


def _buffer_degrees(meters: float) -> float:
    return (meters * 2) / _METERS_PER_DEGREE_LAT


def _check_pair(
    poly_a: Polygon,
    poly_b: Polygon,
    pair: tuple[int, int],
    gap_threshold_meters: float,
    overlap_threshold_square_meters: float,
    near_duplicate_iou_threshold: float,
) -> GeometryIssue | None:
    mean_lat = (poly_a.centroid.y + poly_b.centroid.y) / 2
    proj_a = _project_to_meters(poly_a, mean_lat)
    proj_b = _project_to_meters(poly_b, mean_lat)

    if proj_a.intersects(proj_b):
        intersection = proj_a.intersection(proj_b)
        overlap_area = intersection.area

        if overlap_area > 0:
            union_area = proj_a.union(proj_b).area
            iou = overlap_area / union_area if union_area > 0 else 0
            if iou >= near_duplicate_iou_threshold:
                return GeometryIssue(
                    kind="near_duplicate",
                    placemark_indices=list(pair),
                    severity="large",
                    area_square_meters=round(overlap_area, 2),
                )

            severity = (
                "small" if overlap_area <= overlap_threshold_square_meters else "large"
            )
            return GeometryIssue(
                kind="overlap",
                placemark_indices=list(pair),
                severity=severity,
                area_square_meters=round(overlap_area, 2),
            )
        return None

    distance = proj_a.distance(proj_b)
    if 0 < distance <= gap_threshold_meters * 3:
        severity = "small" if distance <= gap_threshold_meters else "large"
        return GeometryIssue(
            kind="gap",
            placemark_indices=list(pair),
            severity=severity,
            distance_meters=round(distance, 3),
        )

    return None
