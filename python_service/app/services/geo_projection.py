"""Shared equirectangular meters-projection helpers, used by geometry_metrics,
geometry_qc, and geometry_fix. Adequate for small agricultural parcels —
not a substitute for a real geodesic library at country scale.
"""

from __future__ import annotations

import math

METERS_PER_DEGREE_LAT = 111_320.0


def meters_per_degree_lon(lat: float) -> float:
    return METERS_PER_DEGREE_LAT * max(math.cos(math.radians(lat)), 0.01)


def to_meters(lon: float, lat: float, mean_lat: float) -> tuple[float, float]:
    return lon * meters_per_degree_lon(mean_lat), lat * METERS_PER_DEGREE_LAT


def to_degrees(x: float, y: float, mean_lat: float) -> tuple[float, float]:
    return x / meters_per_degree_lon(mean_lat), y / METERS_PER_DEGREE_LAT
