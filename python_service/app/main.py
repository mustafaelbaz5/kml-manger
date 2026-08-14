from __future__ import annotations

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.models.schemas import HealthResponse
from app.routers.kml_router import router as kml_router

APP_VERSION = "1.0.0"

app = FastAPI(title="KML Manager Service", version=APP_VERSION)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(kml_router)


@app.get("/health", response_model=HealthResponse)
async def health() -> dict:
    return {"status": "ok", "version": APP_VERSION}
