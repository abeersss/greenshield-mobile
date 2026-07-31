from __future__ import annotations

import json

from fastapi import APIRouter, HTTPException

from app.core import storage

router = APIRouter(prefix="/v1/jobs", tags=["jobs"])


@router.get("/{job_id}")
def get_job(job_id: str) -> dict:
    """File-analysis jobs are async (upload -> scan -> result); URL/text
    analysis is synchronous and never creates a job row. This endpoint only
    serves the async file-analysis path, which is NOT implemented in this
    MVP slice (Workstream covers URL/text; file-analysis backend work is a
    documented follow-up, not silently faked here)."""
    row = storage.get_job(job_id)
    if row is None:
        raise HTTPException(status_code=404, detail="job_not_found")
    return {
        "job_id": row["job_id"],
        "status": row["status"],
        "result": json.loads(row["result_json"]) if row["result_json"] else None,
    }
