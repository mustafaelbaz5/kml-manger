from __future__ import annotations

from pydantic import BaseModel


class DescriptionFields(BaseModel):
    holding_number: str | None = None
    owner_name: str | None = None
    national_id: str | None = None
    association_name: str | None = None
    basin_name: str | None = None
    land_number: str | None = None
    feddan: str | None = None
    qirat: str | None = None
    sahm: str | None = None
    area: str | None = None
    crop_type: str | None = None
    reform_type: str | None = None
    credit_type: str | None = None
    notes: str | None = None


class ParsedDescription(BaseModel):
    raw_text: str
    fields: DescriptionFields
    has_description: bool


class Placemark(BaseModel):
    index: int
    raw_title: str
    title_kind: str
    folder_path: list[str]
    coordinates: list[list[tuple[float, float]]] | None
    description: ParsedDescription
    has_geometry: bool
    has_description: bool
    problems: list[str]
    is_ok: bool


class ProblemStat(BaseModel):
    count: int
    percent: float


class Statistics(BaseModel):
    total: int
    ok_count: int
    ok_percent: float
    problems: dict[str, ProblemStat]


class AnalyzeResponse(BaseModel):
    file_name: str
    statistics: Statistics
    placemarks: list[Placemark]


class HealthResponse(BaseModel):
    status: str
    version: str
