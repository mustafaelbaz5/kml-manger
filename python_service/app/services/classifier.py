"""Classifies each parsed placemark per PLAN.md Phase 1 categories:
real ID, Google Earth UUID, empty/untitled title, Arabic name instead of ID,
duplicate ID, no geometry, no description.

Duplicate detection needs the full set of placemarks (a title isn't a
duplicate in isolation), so it's a separate pass over the whole list.
"""

from __future__ import annotations

import re
from collections import Counter

_UUID_RE = re.compile(
    r"^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$"
)
_UNTITLED_RE = re.compile(r"^(untitled polygon|untitled path|untitled)\s*\d*$", re.IGNORECASE)
_ARABIC_RE = re.compile(r"[؀-ۿ]")
_REAL_ID_RE = re.compile(r"^\d+$|^[A-Za-z0-9][A-Za-z0-9\-_/]{1,}$")


def title_kind(raw_title: str) -> str:
    """Classifies a single title in isolation: real_id | uuid | empty |
    arabic_name | untitled | ambiguous."""
    title = (raw_title or "").strip()

    if not title:
        return "empty"
    if _UNTITLED_RE.match(title):
        return "empty"
    if _UUID_RE.match(title):
        return "uuid"
    if _ARABIC_RE.search(title):
        return "arabic_name"
    if _REAL_ID_RE.match(title):
        return "real_id"
    return "ambiguous"


def classify_placemarks(placemarks: list[dict]) -> list[dict]:
    """Takes parsed placemarks (raw_title/raw_description/coordinates) and
    returns them enriched with `title_kind`, `problems` (list of category
    strings), and `has_geometry`/`has_description` flags."""

    id_counts = Counter(
        p["raw_title"].strip()
        for p in placemarks
        if title_kind(p["raw_title"]) == "real_id"
    )

    enriched = []
    for p in placemarks:
        kind = title_kind(p["raw_title"])
        has_geometry = bool(p.get("coordinates"))
        has_description = bool((p.get("raw_description") or "").strip())

        problems: list[str] = []
        if kind == "empty":
            problems.append("empty_title")
        elif kind == "uuid":
            problems.append("uuid_title")
        elif kind == "arabic_name":
            problems.append("arabic_name_title")
        elif kind == "real_id" and id_counts[p["raw_title"].strip()] > 1:
            problems.append("duplicate_id")

        if not has_geometry:
            problems.append("no_geometry")
        if not has_description:
            problems.append("no_description")

        enriched.append(
            {
                **p,
                "title_kind": kind,
                "has_geometry": has_geometry,
                "has_description": has_description,
                "problems": problems,
                "is_ok": not problems,
            }
        )

    return enriched


def build_statistics(classified: list[dict]) -> dict:
    total = len(classified)
    counts = Counter()
    for p in classified:
        if p["is_ok"]:
            counts["ok"] += 1
        for problem in p["problems"]:
            counts[problem] += 1

    def pct(n: int) -> float:
        return round((n / total) * 100, 2) if total else 0.0

    return {
        "total": total,
        "ok_count": counts["ok"],
        "ok_percent": pct(counts["ok"]),
        "problems": {
            key: {"count": counts[key], "percent": pct(counts[key])}
            for key in (
                "empty_title",
                "uuid_title",
                "arabic_name_title",
                "duplicate_id",
                "no_geometry",
                "no_description",
            )
        },
    }
