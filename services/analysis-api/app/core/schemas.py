"""Pydantic response/request models.

The URL analysis response shape is dictated verbatim by the product brief:
normalized_url, final_url, severity, confidence, classification, evidence[],
redirect_chain[], provider_results[], recommended_actions[],
analysis_timestamp, limitations[]. Severity and confidence are always two
separate fields — never collapsed into one "score".
"""
from __future__ import annotations

from enum import Enum
from typing import Optional

from pydantic import BaseModel, Field


class Severity(str, Enum):
    safe = "safe"
    low = "low"
    medium = "medium"
    high = "high"
    critical = "critical"
    unable_to_determine = "unable_to_determine"


class Classification(str, Enum):
    benign = "benign"
    suspicious_shortener = "suspicious_shortener"
    suspicious_homograph = "suspicious_homograph"
    suspicious_credential_harvesting = "suspicious_credential_harvesting"
    suspicious_brand_mismatch = "suspicious_brand_mismatch"
    malformed = "malformed"
    unable_to_determine = "unable_to_determine"


class EvidenceItem(BaseModel):
    code: str
    description_en: str
    description_ar: str
    weight: int = Field(description="Signed contribution to the heuristic score; not a verdict by itself")


class RedirectHop(BaseModel):
    url: str
    status_code: Optional[int] = None
    blocked_reason: Optional[str] = None


class ProviderResult(BaseModel):
    provider: str
    available: bool
    result: Optional[str] = None
    detail: Optional[str] = None


class UrlAnalysisRequest(BaseModel):
    url: str = Field(min_length=1, max_length=2048)


class UrlAnalysisResponse(BaseModel):
    normalized_url: str
    final_url: Optional[str] = None
    severity: Severity
    confidence: float = Field(ge=0.0, le=1.0)
    classification: Classification
    evidence: list[EvidenceItem]
    redirect_chain: list[RedirectHop]
    provider_results: list[ProviderResult]
    recommended_actions_en: list[str]
    recommended_actions_ar: list[str]
    analysis_timestamp: str
    limitations: list[str]


class ScamCategory(str, Enum):
    urgency = "urgency"
    threats = "threats"
    credential_or_otp_request = "credential_or_otp_request"
    payment_request = "payment_request"
    bank_impersonation = "bank_impersonation"
    government_impersonation = "government_impersonation"
    delivery_scam = "delivery_scam"
    job_scam = "job_scam"
    investment_scam = "investment_scam"
    prize_scam = "prize_scam"
    account_suspension = "account_suspension"
    whatsapp_verification_scam = "whatsapp_verification_scam"
    suspicious_link = "suspicious_link"


class TextAnalysisRequest(BaseModel):
    text: str = Field(min_length=1, max_length=8000)
    language_hint: Optional[str] = Field(default=None, description='"ar", "en", or omitted for auto-detect')


class TextEvidenceItem(BaseModel):
    category: ScamCategory
    description_en: str
    description_ar: str
    matched_pattern: str = Field(description="Which detector fired; never the raw matched user substring, to avoid logging PII")


class TextAnalysisResponse(BaseModel):
    detected_language: str
    severity: Severity
    confidence: float = Field(ge=0.0, le=1.0)
    categories: list[ScamCategory]
    evidence: list[TextEvidenceItem]
    embedded_urls: list[UrlAnalysisResponse]
    recommended_actions_en: list[str]
    recommended_actions_ar: list[str]
    analysis_timestamp: str
    limitations: list[str]


class ReportRequest(BaseModel):
    kind: str = Field(description='"url", "text", or "file"')
    normalized_value_hash: Optional[str] = Field(
        default=None, description="SHA-256 of the reported value, never the raw value"
    )
    severity: Optional[Severity] = None
    note: Optional[str] = Field(default=None, max_length=500)


class ReportAccepted(BaseModel):
    report_id: str
    accepted_at: str


class ErrorResponse(BaseModel):
    error_code: str
    message: str
    request_id: str
