"""Computes per-placemark geometry metrics (point count, area, bounding box)
for the Polygon Detail View. Uses shapely so all geometry math stays on the
Python side, per the app's architecture split.
"""

from __future__ import annotations

from shapely.geometry import Polygon


def compute_geometry_metrics(coordinates: list[list[tuple[float, float]]] | None) -> dict | None:
    if not coordinates:
        return None

    outer_ring = coordinates[0]
    holes = coordinates[1:] if len(coordinates) > 1 else None

    try:
        polygon = Polygon(outer_ring, holes)
    except Exception:
        polygon = None

    point_count = sum(len(ring) for ring in coordinates)
    lons = [pt[0] for ring in coordinates for pt in ring]
    lats = [pt[1] for ring in coordinates for pt in ring]

    return {
        "point_count": point_count,
        "area_square_meters": _geodesic_area_square_meters(outer_ring, holes),
        "is_valid": polygon.is_valid if polygon is not None else False,
        "bounding_box": {
            "min_lon": min(lons),
            "min_lat": min(lats),
            "max_lon": max(lons),
            "max_lat": max(lats),
        },
    }


def _geodesic_area_square_meters(
    outer_ring: list[tuple[float, float]],
    holes: list[list[tuple[float, float]]] | None,
) -> float:
    """Approximates area in square meters using an equirectangular projection
    centered on the ring's mean latitude — adequate for small agricultural
    parcels where higher-precision geodesic libraries would be overkill."""
    import math

    def ring_area_m2(ring: list[tuple[float, float]]) -> float:
        if len(ring) < 3:
            return 0.0
        mean_lat = sum(pt[1] for pt in ring) / len(ring)
        meters_per_deg_lat = 111_320.0
        meters_per_deg_lon = 111_320.0 * math.cos(math.radians(mean_lat))

        projected = [(lon * meters_per_deg_lon, lat * meters_per_deg_lat) for lon, lat in ring]
        area = 0.0
        for i in range(len(projected)):
            x1, y1 = projected[i]
            x2, y2 = projected[(i + 1) % len(projected)]
            area += x1 * y2 - x2 * y1
        return abs(area) / 2.0

    total = ring_area_m2(outer_ring)
    for hole in holes or []:
        total -= ring_area_m2(hole)
    return round(max(total, 0.0), 2)
