from __future__ import annotations

import hashlib

from fastapi import APIRouter, Header, HTTPException

from app.core import storage

router = APIRouter(prefix="/v1/user", tags=["user-data"])


@router.delete("/data")
def delete_user_data(x_user_id: str | None = Header(default=None)) -> dict:
    """Deletes all data this service holds for the calling user.

    This MVP slice's /v1/analyze/url and /v1/analyze/text endpoints are
    anonymous (no user identifier is ever stored against a report), so there
    is genuinely nothing user-scoped to delete here yet — this is a real
    limitation, documented rather than returning a fabricated success count.
    Once authenticated requests start tagging reports with a hashed user ID,
    this must actually delete those rows.
    """
    if not x_user_id:
        raise HTTPException(status_code=400, detail="missing_x_user_id_header")
    user_hash = hashlib.sha256(x_user_id.encode()).hexdigest()
    deleted = storage.delete_user_data(user_hash)
    return {"deleted_rows": deleted, "note": "no_user_scoped_data_stored_by_this_service_yet"}
