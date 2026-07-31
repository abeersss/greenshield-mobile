from __future__ import annotations

import logging
import time
import uuid

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.core.config import settings
from app.routers import analyze, health, jobs, reports, user_data

logging.basicConfig(
    level=logging.INFO,
    format='{"ts":"%(asctime)s","level":"%(levelname)s","logger":"%(name)s","msg":%(message)r}',
)
logger = logging.getLogger("analysis-api")

app = FastAPI(
    title="GreenShield Analysis API",
    version="0.1.0",
    description=(
        "Real staging URL/text scam-analysis service. Rule-based evidence "
        "engine — no hard-coded verdicts, no AI-issued primary verdicts."
    ),
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_allowed_origins,
    allow_methods=["GET", "POST", "DELETE"],
    allow_headers=["*"],
)


@app.middleware("http")
async def request_id_and_logging(request: Request, call_next):
    request_id = request.headers.get("x-request-id", str(uuid.uuid4()))
    start = time.monotonic()
    # Privacy-safe logging: method/path/status/duration/request_id only —
    # never the request body (which may contain a reported URL or scam text).
    response = await call_next(request)
    duration_ms = round((time.monotonic() - start) * 1000, 1)
    response.headers["x-request-id"] = request_id
    logger.info(
        f"{request.method} {request.url.path} status={response.status_code} "
        f"duration_ms={duration_ms} request_id={request_id} env={settings.environment}"
    )
    return response


@app.exception_handler(Exception)
async def unhandled_exception_handler(request: Request, exc: Exception):
    request_id = request.headers.get("x-request-id", str(uuid.uuid4()))
    logger.error(f"unhandled_exception path={request.url.path} request_id={request_id} type={type(exc).__name__}")
    return JSONResponse(
        status_code=500,
        content={"error_code": "internal_error", "message": "An unexpected error occurred.", "request_id": request_id},
    )


app.include_router(health.router)
app.include_router(analyze.router)
app.include_router(reports.router)
app.include_router(jobs.router)
app.include_router(user_data.router)
