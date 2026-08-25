from __future__ import annotations

from fastapi import APIRouter, Form, HTTPException, UploadFile

from app.models.schemas import AnalyzeResponse
from app.services.analyze_service import (
    DEFAULT_GAP_THRESHOLD_METERS,
    DEFAULT_OVERLAP_THRESHOLD_SQUARE_METERS,
    analyze_kml,
)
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
