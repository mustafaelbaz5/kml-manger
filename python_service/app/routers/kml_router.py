from __future__ import annotations

import base64
import json

from fastapi import APIRouter, Form, HTTPException, UploadFile

from app.models.schemas import (
    AnalyzeResponse,
    ExportRequest,
    ExportResponse,
    GeometryFixPreviewRequest,
    GeometryFixPreviewResponse,
)
from app.services.analyze_service import (
    DEFAULT_GAP_THRESHOLD_METERS,
    DEFAULT_OVERLAP_THRESHOLD_SQUARE_METERS,
    analyze_kml,
)
from app.services.export_service import export_kml
from app.services.geometry_fix import compute_fix_preview
from app.services.geometry_qc import GeometryIssue
from app.services.kml_parser import KmlParseError

router = APIRouter(prefix="/kml", tags=["kml"])


@router.post("/analyze", response_model=AnalyzeResponse)
async def analyze(
    file: UploadFile,
    gap_threshold_meters: float = Form(DEFAULT_GAP_THRESHOLD_METERS),
    overlap_threshold_square_meters: float = Form(
        DEFAULT_OVERLAP_THRESHOLD_SQUARE_METERS
    ),
) -> dict:
    if not file.filename or not file.filename.lower().endswith(".kml"):
        raise HTTPException(status_code=400, detail="Only .kml files are supported.")

    file_bytes = await file.read()
    try:
        return analyze_kml(
            file_bytes,
            file.filename,
            gap_threshold_meters=gap_threshold_meters,
            overlap_threshold_square_meters=overlap_threshold_square_meters,
        )
    except KmlParseError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc


@router.post("/geometry-fix-preview", response_model=GeometryFixPreviewResponse)
async def geometry_fix_preview(request: GeometryFixPreviewRequest) -> dict:
    issue = GeometryIssue(
        kind=request.issue.kind,
        placemark_indices=request.issue.placemark_indices,
        severity=request.issue.severity,
        distance_meters=request.issue.distance_meters,
        area_square_meters=request.issue.area_square_meters,
    )
    preview = compute_fix_preview(
        issue, request.coordinates_by_index, request.gap_threshold_meters
    )
    return {
        "issue": request.issue,
        "before": preview.before,
        "after": preview.after,
        "is_fixable": preview.is_fixable,
    }


@router.post("/export", response_model=ExportResponse)
async def export(
    file: UploadFile,
    edits_json: str = Form("[]"),
    geometry_fixes_json: str = Form("[]"),
) -> dict:
    """Accepts the ORIGINAL KML file (re-uploaded from the picked path, never
    a path on the server) plus the pending edits/geometry fixes, and returns
    a brand-new corrected KML as base64. The original bytes are only ever
    read here — nothing is written back to the source path."""
    if not file.filename or not file.filename.lower().endswith(".kml"):
        raise HTTPException(status_code=400, detail="Only .kml files are supported.")

    original_bytes = await file.read()

    try:
        edits = json.loads(edits_json)
        geometry_fixes = json.loads(geometry_fixes_json)
    except json.JSONDecodeError as exc:
        raise HTTPException(status_code=400, detail=f"Invalid JSON: {exc}") from exc

    edits_by_index = {e["placemark_index"]: e for e in edits}
    geometry_fixes_by_index = {
        f["placemark_index"]: f["coordinates"] for f in geometry_fixes
    }

    try:
        exported_bytes, changed_count = export_kml(
            original_bytes, edits_by_index, geometry_fixes_by_index
        )
    except Exception as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc

    export_name = f"{file.filename.rsplit('.', 1)[0]}_corrected.kml"
    return {
        "file_name": export_name,
        "kml_base64": base64.b64encode(exported_bytes).decode("ascii"),
        "changed_placemark_count": changed_count,
    }
