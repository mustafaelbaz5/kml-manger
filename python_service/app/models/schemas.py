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


class BoundingBox(BaseModel):
    min_lon: float
    min_lat: float
    max_lon: float
    max_lat: float


class GeometryMetrics(BaseModel):
    point_count: int
    area_square_meters: float
    is_valid: bool
    bounding_box: BoundingBox


class Placemark(BaseModel):
    index: int
    raw_title: str
    title_kind: str
    folder_path: list[str]
    coordinates: list[list[tuple[float, float]]] | None
    description: ParsedDescription
    geometry_metrics: GeometryMetrics | None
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


class GeometryIssueSchema(BaseModel):
    kind: str
    placemark_indices: list[int]
    severity: str
    distance_meters: float | None = None
    area_square_meters: float | None = None


class AnalyzeResponse(BaseModel):
    file_name: str
    statistics: Statistics
    placemarks: list[Placemark]
    geometry_issues: list[GeometryIssueSchema]


class HealthResponse(BaseModel):
    status: str
    version: str


class GeometryFixPreviewRequest(BaseModel):
    issue: GeometryIssueSchema
    coordinates_by_index: dict[int, list[list[tuple[float, float]]]]
    gap_threshold_meters: float = 0.05


class GeometryFixPreviewResponse(BaseModel):
    issue: GeometryIssueSchema
    before: dict[int, list[list[tuple[float, float]]]]
    after: dict[int, list[list[tuple[float, float]]]]
    is_fixable: bool


class DescriptionFieldEdit(BaseModel):
    field: str
    value: str | None


class PlacemarkEditRequest(BaseModel):
    placemark_index: int
    title: str | None = None
    description_field_overrides: dict[str, str | None] | None = None


class GeometryFixApplyRequest(BaseModel):
    placemark_index: int
    coordinates: list[list[tuple[float, float]]]


class ExportRequest(BaseModel):
    edits: list[PlacemarkEditRequest] = []
    geometry_fixes: list[GeometryFixApplyRequest] = []


class ExportResponse(BaseModel):
    file_name: str
    kml_base64: str
    changed_placemark_count: int
