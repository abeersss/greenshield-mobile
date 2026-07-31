from __future__ import annotations

import uuid
from datetime import datetime, timezone

from fastapi import APIRouter

from app.core import storage
from app.core.schemas import ReportAccepted, ReportRequest

router = APIRouter(prefix="/v1", tags=["reports"])


@router.post("/reports", response_model=ReportAccepted, status_code=202)
def create_report(payload: ReportRequest) -> ReportAccepted:
    report_id = str(uuid.uuid4())
    created_at = datetime.now(timezone.utc).isoformat()
    storage.insert_report(
        report_id=report_id,
        kind=payload.kind,
        value_hash=payload.normalized_value_hash,
        severity=payload.severity.value if payload.severity else None,
        note=payload.note,
        created_at=created_at,
    )
    return ReportAccepted(report_id=report_id, accepted_at=created_at)
