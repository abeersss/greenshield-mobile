"""SSRF-safe redirect resolution.

Never lets the analysis engine connect to localhost, loopback, private,
link-local, or cloud-metadata addresses — including via a redirect chain
that starts at a public host and hops to an internal one. Every hop's
resolved IP is checked BEFORE connecting, not just the original hostname,
which is the actual SSRF hole this class exists to close.
"""
from __future__ import annotations

import ipaddress
import socket
from dataclasses import dataclass, field

import httpx

from app.core.config import settings
from app.core.schemas import RedirectHop

# Cloud metadata endpoints (AWS/GCP/Azure/DigitalOcean all use 169.254.169.254;
# also block the IPv6 link-local metadata range some providers expose).
_METADATA_IPS = {"169.254.169.254"}


class RedirectBlocked(Exception):
    def __init__(self, reason: str):
        self.reason = reason
        super().__init__(reason)


def _is_blocked_ip(ip: ipaddress.IPv4Address | ipaddress.IPv6Address) -> str | None:
    if ip.is_loopback:
        return "loopback_address"
    if ip.is_private:
        return "private_address"
    if ip.is_link_local:
        return "link_local_address"
    if ip.is_multicast:
        return "multicast_address"
    if ip.is_reserved:
        return "reserved_address"
    if ip.is_unspecified:
        return "unspecified_address"
    if str(ip) in _METADATA_IPS:
        return "cloud_metadata_address"
    return None


def resolve_host_safety(hostname: str) -> str | None:
    """Resolve every A/AAAA record for hostname and return a block reason if
    ANY of them is disallowed. Returning None means the hostname is safe to
    connect to right now (DNS can still change later — callers must re-check
    per redirect hop, never cache this across hops)."""
    try:
        infos = socket.getaddrinfo(hostname, None)
    except socket.gaierror:
        return "dns_resolution_failed"
    for info in infos:
        raw_ip = info[4][0]
        try:
            ip = ipaddress.ip_address(raw_ip.split("%")[0])
        except ValueError:
            continue
        reason = _is_blocked_ip(ip)
        if reason is not None:
            return reason
    return None


@dataclass
class ResolvedRedirect:
    final_url: str
    chain: list[RedirectHop] = field(default_factory=list)
    truncated: bool = False


def resolve_redirects_safely(start_url: str, parsed_hostname: str) -> ResolvedRedirect:
    """Follow redirects manually (httpx follow_redirects=False) so every hop's
    destination host is SSRF-checked before it is ever connected to.

    In this sandbox / CI, ALLOW_OUTBOUND_REQUESTS defaults to false so unit
    tests never depend on live network access — the function then returns
    the start URL unresolved with a hop marked accordingly, and the caller
    surfaces that as a limitation rather than silently pretending it was
    checked.
    """
    chain: list[RedirectHop] = [RedirectHop(url=start_url)]

    if not settings.allow_outbound_requests:
        chain[0].blocked_reason = "outbound_requests_disabled_in_this_environment"
        return ResolvedRedirect(final_url=start_url, chain=chain, truncated=False)

    block_reason = resolve_host_safety(parsed_hostname)
    if block_reason is not None:
        chain[0].blocked_reason = block_reason
        return ResolvedRedirect(final_url=start_url, chain=chain, truncated=False)

    current = start_url
    timeout = httpx.Timeout(
        connect=settings.connect_timeout_seconds, read=settings.total_timeout_seconds,
        write=settings.total_timeout_seconds, pool=settings.total_timeout_seconds,
    )
    with httpx.Client(follow_redirects=False, timeout=timeout) as client:
        for _ in range(settings.max_redirects):
            try:
                resp = client.head(current)
            except httpx.HTTPError as exc:
                chain[-1].blocked_reason = f"request_failed:{type(exc).__name__}"
                break
            chain[-1].status_code = resp.status_code
            if resp.status_code not in (301, 302, 303, 307, 308):
                return ResolvedRedirect(final_url=current, chain=chain)
            location = resp.headers.get("location")
            if not location:
                break
            from urllib.parse import urljoin, urlparse

            next_url = urljoin(current, location)
            next_host = urlparse(next_url).hostname or ""
            next_reason = resolve_host_safety(next_host)
            hop = RedirectHop(url=next_url)
            if next_reason is not None:
                hop.blocked_reason = next_reason
                chain.append(hop)
                return ResolvedRedirect(final_url=current, chain=chain, truncated=True)
            chain.append(hop)
            current = next_url
        else:
            return ResolvedRedirect(final_url=current, chain=chain, truncated=True)

    return ResolvedRedirect(final_url=current, chain=chain)
