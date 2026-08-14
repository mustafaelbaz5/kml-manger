from __future__ import annotations

from pathlib import Path

from app.services.analyze_service import analyze_kml

SAMPLE_PATH = Path(__file__).parent / "sample.kml"


def test_analyze_sample_kml():
    file_bytes = SAMPLE_PATH.read_bytes()
    result = analyze_kml(file_bytes, "sample.kml")

    assert result["statistics"]["total"] == 6
    assert result["statistics"]["problems"]["duplicate_id"]["count"] == 2
    assert result["statistics"]["problems"]["uuid_title"]["count"] == 1
    assert result["statistics"]["problems"]["empty_title"]["count"] == 1
    assert result["statistics"]["problems"]["arabic_name_title"]["count"] == 1
    assert result["statistics"]["problems"]["no_geometry"]["count"] == 1

    first = result["placemarks"][0]
    assert first["title_kind"] == "real_id"
    assert first["description"]["fields"]["owner_name"] == "أحمد علي"
    assert first["description"]["fields"]["holding_number"] == "1023"
    assert "duplicate_id" in first["problems"]

    last = result["placemarks"][-1]
    assert last["has_geometry"] is False
    assert "no_geometry" in last["problems"]
