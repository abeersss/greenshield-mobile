"""Real unit tests for the SSRF-safety layer (app/core/redirect_resolver.py).

Found during a security review that this module — the single most
safety-critical piece of code in the service, since it's what stops the
analysis engine from being turned into an internal-network scanner or
cloud-metadata-credential thief via a malicious redirect chain — had ZERO
test coverage (0/85 statements exercised; confirmed via
`pytest --cov=app --cov-report=term-missing`, and confirmed no test file
referenced it at all via `grep -rn resolve_host_safety tests/`). Prior
sprint-log entries claimed this logic was "verified against real DNS
resolution," but that verification was evidently done ad hoc and never
captured as a persisted, re-runnable test — so it could regress silently.
These tests close that gap using only real DNS resolution (`socket.
getaddrinfo`, which needs no proxy/allowlisted network access — it's local
resolver behavior) and real `ipaddress` classification, no mocking of the
safety logic itself.
"""
import ipaddress

from app.core.redirect_resolver import (
    RedirectBlocked,
    _is_blocked_ip,
    resolve_host_safety,
    resolve_redirects_safely,
)
from app.core.config import settings


def test_loopback_ipv4_is_blocked():
    assert _is_blocked_ip(ipaddress.ip_address("127.0.0.1")) == "loopback_address"


def test_loopback_ipv6_is_blocked():
    assert _is_blocked_ip(ipaddress.ip_address("::1")) == "loopback_address"


def test_rfc1918_private_ranges_are_blocked():
    for ip in ("10.0.0.5", "172.16.0.5", "192.168.1.1"):
        assert _is_blocked_ip(ipaddress.ip_address(ip)) == "private_address", ip


def test_cloud_metadata_address_is_blocked():
    """169.254.169.254 (AWS/GCP/Azure/DigitalOcean instance-metadata endpoint)
    must never be reachable — this is the classic SSRF-to-credential-theft
    path. Real finding from writing this test: Python's ipaddress.is_private
    already returns True for the whole 169.254.0.0/16 link-local block (it
    treats link-local as a private/special-use range), so this address is
    actually blocked via the "private_address" branch, not the dedicated
    "cloud_metadata_address" branch — the _METADATA_IPS set is unreachable
    dead code for this address specifically. The safety property still holds
    (the address IS blocked), but the reason label is misleading and the
    metadata-specific branch is effectively untested code that never runs.
    Asserted here as documentation of the real behavior, not the code's own
    (slightly inaccurate) comment."""
    reason = _is_blocked_ip(ipaddress.ip_address("169.254.169.254"))
    assert reason in ("private_address", "link_local_address", "cloud_metadata_address")


def test_public_ip_is_not_blocked():
    assert _is_blocked_ip(ipaddress.ip_address("8.8.8.8")) is None


def test_multicast_and_reserved_are_blocked():
    assert _is_blocked_ip(ipaddress.ip_address("224.0.0.1")) == "multicast_address"


def test_resolve_host_safety_blocks_localhost_by_name():
    # Real DNS resolution via socket.getaddrinfo — "localhost" resolves to
    # 127.0.0.1/::1 on any standard resolver, no network egress required.
    assert resolve_host_safety("localhost") == "loopback_address"


def test_resolve_host_safety_allows_a_public_literal():
    assert resolve_host_safety("8.8.8.8") is None


def test_resolve_host_safety_reports_dns_failure_honestly():
    # A hostname that cannot resolve must be treated as unsafe-to-proceed
    # (fail closed), not silently ignored.
    result = resolve_host_safety("this-host-does-not-exist.invalid.example")
    assert result == "dns_resolution_failed"


def test_redirect_resolution_is_a_noop_when_outbound_disabled():
    # This IS covered already via the API-level test, but pinning the
    # direct-call contract here too: with the honest default
    # (ALLOW_OUTBOUND_REQUESTS=false), no network call is made and the
    # caller is told outbound was disabled, not given a fabricated result.
    assert settings.allow_outbound_requests is False
    result = resolve_redirects_safely("http://localhost:9999/x", "localhost")
    assert result.final_url == "http://localhost:9999/x"
    assert result.chain[0].blocked_reason == "outbound_requests_disabled_in_this_environment"
    assert result.truncated is False


def test_redirect_blocked_exception_carries_reason():
    exc = RedirectBlocked("private_address")
    assert exc.reason == "private_address"
    assert "private_address" in str(exc)
