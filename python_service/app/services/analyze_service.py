from __future__ import annotations

from app.services.classifier import build_statistics, classify_placemarks
from app.services.description_parser import parse_description
from app.services.kml_parser import parse_kml_file


def analyze_kml(file_bytes: bytes, file_name: str) -> dict:
    raw_placemarks = parse_kml_file(file_bytes)
    classified = classify_placemarks(raw_placemarks)

    placemarks = []
    for p in classified:
        placemarks.append(
            {
                **p,
                "description": parse_description(p["raw_description"]),
            }
        )

    statistics = build_statistics(classified)

    return {
        "file_name": file_name,
        "statistics": statistics,
        "placemarks": placemarks,
    }
