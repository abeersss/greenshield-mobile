from __future__ import annotations

import uuid

from fastapi import APIRouter, HTTPException, Request

from app.core.rate_limit import rate_limiter
from app.core.schemas import TextAnalysisRequest, TextAnalysisResponse, UrlAnalysisRequest, UrlAnalysisResponse
from app.core.text_analysis import analyze_text
from app.core.url_analysis import analyze_url

router = APIRouter(prefix="/v1/analyze", tags=["analyze"])


def _enforce_rate_limit(request: Request) -> None:
    client_key = request.client.host if request.client else "unknown"
    if not rate_limiter.allow(client_key):
        raise HTTPException(status_code=429, detail="rate_limit_exceeded")


@router.post("/url", response_model=UrlAnalysisResponse)
def analyze_url_endpoint(payload: UrlAnalysisRequest, request: Request) -> UrlAnalysisResponse:
    _enforce_rate_limit(request)
    request_id = request.headers.get("x-request-id", str(uuid.uuid4()))
    try:
        return analyze_url(payload.url)
    except Exception as exc:  # pragma: no cover - defensive, real bugs surface via tests
        raise HTTPException(
            status_code=500, detail={"error_code": "analysis_failed", "request_id": request_id}
        ) from exc


@router.post("/text", response_model=TextAnalysisResponse)
def analyze_text_endpoint(payload: TextAnalysisRequest, request: Request) -> TextAnalysisResponse:
    _enforce_rate_limit(request)
    request_id = request.headers.get("x-request-id", str(uuid.uuid4()))
    try:
        return analyze_text(payload.text, payload.language_hint)
    except Exception as exc:  # pragma: no cover
        raise HTTPException(
            status_code=500, detail={"error_code": "analysis_failed", "request_id": request_id}
        ) from exc
