"""Parses raw KML XML into placemark dictionaries. No classification or
description parsing here — that belongs in classifier.py / description_parser.py."""

from __future__ import annotations

from lxml import etree

KML_NS = {"kml": "http://www.opengis.net/kml/2.2"}


class KmlParseError(Exception):
    pass


def parse_kml_file(file_bytes: bytes) -> list[dict]:
    try:
        root = etree.fromstring(file_bytes)
    except etree.XMLSyntaxError as exc:
        raise KmlParseError(f"Invalid XML: {exc}") from exc

    placemarks = []
    for index, placemark_el in enumerate(root.iter("{http://www.opengis.net/kml/2.2}Placemark")):
        placemarks.append(_parse_placemark(placemark_el, index))
    return placemarks


def _parse_placemark(el: etree._Element, index: int) -> dict:
    name_el = el.find("kml:name", KML_NS)
    desc_el = el.find("kml:description", KML_NS)
    folder_path = _folder_path(el)
    coordinates = _extract_coordinates(el)

    return {
        "index": index,
        "raw_title": (name_el.text or "").strip() if name_el is not None else "",
        "raw_description": (desc_el.text or "").strip() if desc_el is not None else "",
        "folder_path": folder_path,
        "coordinates": coordinates,
    }


def _folder_path(el: etree._Element) -> list[str]:
    path = []
    parent = el.getparent()
    while parent is not None:
        tag = etree.QName(parent.tag).localname
        if tag == "Folder":
            name_el = parent.find("kml:name", KML_NS)
            if name_el is not None and name_el.text:
                path.insert(0, name_el.text.strip())
        parent = parent.getparent()
    return path


def _extract_coordinates(el: etree._Element) -> list[list[tuple[float, float]]] | None:
    """Returns polygon rings as [[(lon, lat), ...], ...] — outer boundary first,
    followed by any inner boundaries (holes). None if placemark has no Polygon."""
    polygon_el = el.find(".//kml:Polygon", KML_NS)
    if polygon_el is None:
        return None

    rings: list[list[tuple[float, float]]] = []

    outer_coords_el = polygon_el.find(
        "kml:outerBoundaryIs/kml:LinearRing/kml:coordinates", KML_NS
    )
    if outer_coords_el is None or not (outer_coords_el.text or "").strip():
        return None
    rings.append(_parse_coordinate_text(outer_coords_el.text))

    for inner_el in polygon_el.findall(
        "kml:innerBoundaryIs/kml:LinearRing/kml:coordinates", KML_NS
    ):
        if inner_el.text and inner_el.text.strip():
            rings.append(_parse_coordinate_text(inner_el.text))

    return rings


def _parse_coordinate_text(text: str) -> list[tuple[float, float]]:
    points = []
    for token in text.strip().split():
        parts = token.split(",")
        if len(parts) < 2:
            continue
        lon, lat = float(parts[0]), float(parts[1])
        points.append((lon, lat))
    return points
