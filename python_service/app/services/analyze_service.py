from __future__ import annotations

from dataclasses import asdict

from app.services.classifier import build_statistics, classify_placemarks
from app.services.description_parser import parse_description
from app.services.geometry_metrics import compute_geometry_metrics
from app.services.geometry_qc import detect_geometry_issues
from app.services.kml_parser import parse_kml_file

DEFAULT_GAP_THRESHOLD_METERS = 0.05
DEFAULT_OVERLAP_THRESHOLD_SQUARE_METERS = 1.0


def analyze_kml(
    file_bytes: bytes,
    file_name: str,
    gap_threshold_meters: float = DEFAULT_GAP_THRESHOLD_METERS,
    overlap_threshold_square_meters: float = DEFAULT_OVERLAP_THRESHOLD_SQUARE_METERS,
) -> dict:
    raw_placemarks = parse_kml_file(file_bytes)
    classified = classify_placemarks(raw_placemarks)

    placemarks = []
    for p in classified:
        placemarks.append(
            {
                **p,
                "description": parse_description(p["raw_description"]),
                "geometry_metrics": compute_geometry_metrics(p.get("coordinates")),
            }
        )

    statistics = build_statistics(classified)

    geometry_issues = detect_geometry_issues(
        classified,
        gap_threshold_meters=gap_threshold_meters,
        overlap_threshold_square_meters=overlap_threshold_square_meters,
    )

    return {
        "file_name": file_name,
        "statistics": statistics,
        "placemarks": placemarks,
        "geometry_issues": [asdict(issue) for issue in geometry_issues],
    }
