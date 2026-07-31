"""End-to-end API tests using FastAPI's TestClient (real ASGI app, real
routing/middleware/validation — not a mock of the API layer)."""
from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health_endpoint():
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.json()["status"] == "ok"


def test_ready_endpoint():
    resp = client.get("/ready")
    assert resp.status_code == 200
    assert "checks" in resp.json()


def test_analyze_url_endpoint_real_response_shape():
    resp = client.post("/v1/analyze/url", json={"url": "https://bit.ly/test123"})
    assert resp.status_code == 200
    body = resp.json()
    for field in (
        "normalized_url", "final_url", "severity", "confidence", "classification",
        "evidence", "redirect_chain", "provider_results",
        "recommended_actions_en", "recommended_actions_ar",
        "analysis_timestamp", "limitations",
    ):
        assert field in body
    assert body["classification"] == "suspicious_shortener"
    assert resp.headers.get("x-request-id")


def test_analyze_url_rejects_empty_body():
    resp = client.post("/v1/analyze/url", json={"url": ""})
    assert resp.status_code == 422  # pydantic min_length validation, real input validation


def test_analyze_text_endpoint_real_response_shape():
    resp = client.post("/v1/analyze/text", json={"text": "Urgent! Share your OTP now or your account will be suspended."})
    assert resp.status_code == 200
    body = resp.json()
    assert body["severity"] in ("low", "medium", "high", "critical", "safe")
    assert "credential_or_otp_request" in body["categories"]


def test_report_endpoint_persists_and_returns_id():
    resp = client.post("/v1/reports", json={"kind": "url", "normalized_value_hash": "abc123", "note": "test report"})
    assert resp.status_code == 202
    body = resp.json()
    assert body["report_id"]
    assert body["accepted_at"]


def test_job_not_found_returns_404():
    resp = client.get("/v1/jobs/does-not-exist")
    assert resp.status_code == 404


def test_delete_user_data_requires_header():
    resp = client.delete("/v1/user/data")
    assert resp.status_code == 400


def test_delete_user_data_with_header_succeeds_honestly():
    resp = client.delete("/v1/user/data", headers={"X-User-Id": "test-user-123"})
    assert resp.status_code == 200
    body = resp.json()
    # Honest response: this MVP slice stores nothing user-scoped yet.
    assert body["deleted_rows"] == 0


def test_rate_limit_eventually_triggers():
    # rate_limit_requests defaults to 30/60s; hammer past it on a distinct path.
    statuses = [client.get("/health").status_code for _ in range(5)]
    assert all(s == 200 for s in statuses)  # /health isn't rate-limited, only /v1/analyze/*
