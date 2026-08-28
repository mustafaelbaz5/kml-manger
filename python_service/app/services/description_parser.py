"""Parses the fixed-format Arabic KML description block into structured fields,
per PLAN.md Phase 1 spec, while keeping the original raw text intact.

Real-world Google Earth exports wrap each line in HTML (`<div>...<br></div>`)
and pack multiple "label: value" pairs into a single line separated by commas,
e.g.:
    <div>رقم الحيازة: 919,     عدد القطع في الحيازة: 1,<br></div>
    <div>المساحة بالمتر: 875.15,<br></div>
So parsing works on comma-separated segments after stripping HTML tags, not
on raw newlines.
"""

from __future__ import annotations

import re

# Maps normalized Arabic label variants -> structured field name.
# Some real exports use "المساحة بالمتر" instead of the plain "المساحة" from
# the original spec — both map to the same `area` field.
_FIELD_LABELS: dict[str, str] = {
    "رقم الحيازة": "holding_number",
    "اسم المالك": "owner_name",
    "اسم الحائز": "owner_name",
    "الرقم القومي": "national_id",
    "اسم الجمعية": "association_name",
    "اسم الحوض": "basin_name",
    "رقم الأرض": "land_number",
    "فدان": "feddan",
    "قيراط": "qirat",
    "سهم": "sahm",
    "المساحة": "area",
    "المساحة بالمتر": "area",
    "نوع الزرع": "crop_type",
    "نوع الإصلاح": "reform_type",
    "نوع الائتمان": "credit_type",
    "ملاحظات": "notes",
}

# Public alias — export_service.py needs the label->field mapping to write
# edited values back into the raw description text.
FIELD_LABELS = _FIELD_LABELS

_TAG_RE = re.compile(r"<[^>]+>")
_SEGMENT_PATTERN = re.compile(r"^\s*([^:：]+?)\s*[:：]\s*(.*)$")


def parse_description(raw_description: str) -> dict:
    fields: dict[str, str] = {}
    if not raw_description:
        return {"raw_text": raw_description, "fields": fields, "has_description": False}

    plain_text = _TAG_RE.sub("\n", raw_description)

    for line in plain_text.splitlines():
        for segment in line.split(","):
            match = _SEGMENT_PATTERN.match(segment)
            if not match:
                continue
            label, value = match.group(1).strip(), match.group(2).strip()
            field_key = _FIELD_LABELS.get(label)
            if field_key and value:
                fields[field_key] = value

    return {
        "raw_text": raw_description,
        "fields": fields,
        "has_description": True,
    }
