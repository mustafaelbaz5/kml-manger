from __future__ import annotations

from pathlib import Path

from lxml import etree

from app.services.export_service import export_kml
from app.services.kml_parser import KML_NS, parse_kml_file

SAMPLE_PATH = Path(__file__).parent / "sample.kml"


def test_export_with_no_edits_preserves_original_bytes_semantically():
    original = SAMPLE_PATH.read_bytes()
    exported, changed_count = export_kml(original, {}, {})

    assert changed_count == 0
    # Re-parsing the export should yield identical placemark data to the original.
    assert parse_kml_file(exported) == parse_kml_file(original)


def test_export_never_mutates_the_original_bytes_object():
    original = SAMPLE_PATH.read_bytes()
    original_copy = bytes(original)

    export_kml(original, {0: {"title": "9999"}}, {})

    assert original == original_copy


def test_title_edit_is_applied():
    original = SAMPLE_PATH.read_bytes()
    exported, changed_count = export_kml(original, {0: {"title": "9999"}}, {})

    assert changed_count == 1
    root = etree.fromstring(exported)
    first_placemark = next(root.iter("{http://www.opengis.net/kml/2.2}Placemark"))
    name_el = first_placemark.find("kml:name", KML_NS)
    assert name_el.text == "9999"


def test_description_field_override_is_applied():
    original = SAMPLE_PATH.read_bytes()
    exported, _ = export_kml(
        original,
        {0: {"description_field_overrides": {"owner_name": "New Owner"}}},
        {},
    )

    root = etree.fromstring(exported)
    first_placemark = next(root.iter("{http://www.opengis.net/kml/2.2}Placemark"))
    desc_el = first_placemark.find("kml:description", KML_NS)
    assert "New Owner" in desc_el.text


def test_geometry_fix_is_applied():
    original = SAMPLE_PATH.read_bytes()
    new_ring = [(31.0, 30.0), (31.002, 30.0), (31.002, 30.002), (31.0, 30.002), (31.0, 30.0)]
    exported, changed_count = export_kml(original, {}, {0: [new_ring]})

    assert changed_count == 1
    parsed = parse_kml_file(exported)
    assert parsed[0]["coordinates"][0] == new_ring
