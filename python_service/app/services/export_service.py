"""Phase 8 — Export.

Re-parses the ORIGINAL file bytes (never the analyzed/mutated in-memory
model) into a fresh lxml tree, applies only the requested title/description/
geometry edits to that in-memory copy, and serializes a brand-new KML.

The source bytes passed in are never written back anywhere — this function
only ever returns new bytes. Callers (the API layer) must always write the
result to a new file path, never overwrite the original.
"""

from __future__ import annotations

import re

from lxml import etree

from app.services.description_parser import FIELD_LABELS
from app.services.kml_parser import KML_NS

_KML_NS_URI = KML_NS["kml"]


def export_kml(
    original_file_bytes: bytes,
    edits_by_index: dict[int, dict],
    geometry_fixes_by_index: dict[int, list[list[tuple[float, float]]]],
) -> tuple[bytes, int]:
    root = etree.fromstring(original_file_bytes)

    placemark_els = list(root.iter(f"{{{_KML_NS_URI}}}Placemark"))
    changed_count = 0

    for index, placemark_el in enumerate(placemark_els):
        edit = edits_by_index.get(index)
        new_coordinates = geometry_fixes_by_index.get(index)

        if edit is None and new_coordinates is None:
            continue

        changed_count += 1

        if edit is not None:
            if edit.get("title") is not None:
                _set_title(placemark_el, edit["title"])
            if edit.get("description_field_overrides"):
                _apply_description_overrides(
                    placemark_el, edit["description_field_overrides"]
                )

        if new_coordinates is not None:
            _set_outer_boundary(placemark_el, new_coordinates[0])

    xml_bytes = etree.tostring(
        root, xml_declaration=True, encoding="UTF-8", pretty_print=True
    )
    return xml_bytes, changed_count


def _set_title(placemark_el: etree._Element, new_title: str) -> None:
    name_el = placemark_el.find("kml:name", KML_NS)
    if name_el is None:
        name_el = etree.SubElement(placemark_el, f"{{{_KML_NS_URI}}}name")
        placemark_el.insert(0, name_el)
    name_el.text = new_title


def _apply_description_overrides(
    placemark_el: etree._Element, overrides: dict[str, str | None]
) -> None:
    """Rewrites only the recognized "label: value" lines inside the
    description's raw text that have a pending override, leaving every
    other line (including ones this app doesn't parse) untouched."""
    desc_el = placemark_el.find("kml:description", KML_NS)
    if desc_el is None or not desc_el.text:
        return

    reverse_labels = {}
    for label, field_key in FIELD_LABELS.items():
        reverse_labels.setdefault(field_key, label)

    text = desc_el.text
    for field_key, new_value in overrides.items():
        if new_value is None:
            continue
        label = reverse_labels.get(field_key)
        if label is None:
            continue
        text = _replace_field_value(text, label, new_value)

    desc_el.text = text


def _replace_field_value(text: str, label: str, new_value: str) -> str:
    pattern = re.compile(rf"({re.escape(label)}\s*[:：]\s*)([^,<\n]*)")
    if pattern.search(text):
        return pattern.sub(lambda m: m.group(1) + new_value, text, count=1)
    return text


def _set_outer_boundary(
    placemark_el: etree._Element, ring: list[tuple[float, float]]
) -> None:
    coords_el = placemark_el.find(
        ".//kml:outerBoundaryIs/kml:LinearRing/kml:coordinates", KML_NS
    )
    if coords_el is None:
        return
    coords_el.text = " ".join(f"{lon},{lat},0" for lon, lat in ring)
