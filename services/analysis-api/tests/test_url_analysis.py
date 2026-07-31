"""Real unit tests for the URL heuristic engine — run with `pytest` from
services/analysis-api. These exercise app/core/url_analysis.py directly, no
mocking of the analysis logic itself (only outbound network is disabled via
ALLOW_OUTBOUND_REQUESTS=false, which is the honest default for CI/sandbox
and is asserted on explicitly below rather than hidden)."""
from app.core.schemas import Classification, Severity
from app.core.url_analysis import analyze_url


def test_plain_https_domain_is_low_risk():
    result = analyze_url("https://example.com/about")
    assert result.severity in (Severity.safe, Severity.low)
    assert result.classification == Classification.benign


def test_raw_ip_literal_is_flagged():
    result = analyze_url("http://192.168.1.50/login")
    codes = {e.code for e in result.evidence}
    assert "raw_ip_address" in codes
    assert "not_https" in codes
    assert result.severity != Severity.safe


def test_known_shortener_is_flagged():
    result = analyze_url("https://bit.ly/abc123")
    codes = {e.code for e in result.evidence}
    assert "url_shortener" in codes
    assert result.classification == Classification.suspicious_shortener


def test_punycode_domain_is_flagged():
    result = analyze_url("https://xn--pypal-4ve.com/login")
    codes = {e.code for e in result.evidence}
    assert "punycode_domain" in codes


def test_brand_mismatch_is_flagged():
    result = analyze_url("https://paypal-secure-login.verify-account.net/signin")
    codes = {e.code for e in result.evidence}
    assert "brand_mismatch" in codes
    assert result.classification == Classification.suspicious_brand_mismatch
    assert result.severity in (Severity.high, Severity.critical)


def test_credential_harvest_keywords_detected():
    result = analyze_url("http://example-updates.com/account/verify/reset-password")
    codes = {e.code for e in result.evidence}
    assert "credential_harvesting_keywords" in codes


def test_javascript_scheme_has_no_hostname_and_is_unable_to_determine():
    # "javascript:alert(1)" has no authority/hostname at all — the honest
    # outcome is unable_to_determine, not a crash and not a silent pass.
    result = analyze_url("javascript:alert(1)")
    assert result.severity == Severity.unable_to_determine
    assert result.classification == Classification.unable_to_determine


def test_non_http_scheme_with_hostname_flagged():
    result = analyze_url("ftp://example.com/file")
    codes = {e.code for e in result.evidence}
    assert "non_web_scheme" in codes


def test_malformed_url_returns_unable_to_determine():
    result = analyze_url("http://")
    assert result.severity == Severity.unable_to_determine
    assert result.classification == Classification.unable_to_determine


def test_outbound_requests_disabled_by_default_and_declared_as_limitation():
    # This is the honest, explicit assertion that this sandbox/CI environment
    # does NOT make live outbound network calls during analysis, and that
    # fact is surfaced in the response rather than silently skipped.
    from app.core.config import settings

    assert settings.allow_outbound_requests is False
    result = analyze_url("https://example.com")
    assert "redirect_resolution_disabled_in_this_environment" in result.limitations


def test_confidence_and_severity_are_independent_fields():
    result = analyze_url("https://example.com")
    assert isinstance(result.severity, Severity)
    assert isinstance(result.confidence, float)
    assert 0.0 <= result.confidence <= 1.0


def test_excessive_subdomains_flagged():
    result = analyze_url("https://a.b.c.d.e.example.com/")
    codes = {e.code for e in result.evidence}
    assert "excessive_subdomains" in codes


def test_suspicious_port_flagged():
    result = analyze_url("http://example.com:8080/login")
    codes = {e.code for e in result.evidence}
    assert "suspicious_port" in codes
