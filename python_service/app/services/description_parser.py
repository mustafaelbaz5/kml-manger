"""Parses the fixed-format Arabic KML description block into structured fields,
per PLAN.md Phase 1 spec, while keeping the original raw text intact.

Expected description lines look like "label: value" (Arabic labels), one per line,
though real-world exports vary in separator/whitespace — matching is tolerant.
"""

from __future__ import annotations

import re

# Maps normalized (whitespace-stripped) Arabic label variants -> structured field name.
_FIELD_LABELS: dict[str, str] = {
    "رقم الحيازة": "holding_number",
    "اسم المالك": "owner_name",
    "الرقم القومي": "national_id",
    "اسم الجمعية": "association_name",
    "اسم الحوض": "basin_name",
    "رقم الأرض": "land_number",
    "فدان": "feddan",
    "قيراط": "qirat",
    "سهم": "sahm",
    "المساحة": "area",
    "نوع الزرع": "crop_type",
    "نوع الإصلاح": "reform_type",
    "نوع الائتمان": "credit_type",
    "ملاحظات": "notes",
}

_LINE_PATTERN = re.compile(r"^\s*([^:：]+?)\s*[:：]\s*(.*)$")


def parse_description(raw_description: str) -> dict:
    fields: dict[str, str] = {}
    if not raw_description:
        return {"raw_text": raw_description, "fields": fields, "has_description": False}

    for line in raw_description.splitlines():
        match = _LINE_PATTERN.match(line)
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
