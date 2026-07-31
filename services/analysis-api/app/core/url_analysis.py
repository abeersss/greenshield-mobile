"""Real, rule-based URL analysis heuristic engine.

Every signal below inspects the URL structure itself (or, where enabled, the
resolved redirect chain) — nothing here returns a hard-coded verdict for a
specific string. `analyze_url()` always starts from evidence and derives
severity/classification/confidence from the accumulated evidence, per the
brief's "rule and reputation engines generate the evidence first" rule.
"""
from __future__ import annotations

import ipaddress
import re
import unicodedata
from datetime import datetime, timezone
from urllib.parse import urlparse

from app.core.config import settings
from app.core.redirect_resolver import resolve_redirects_safely
from app.core.schemas import (
    Classification,
    EvidenceItem,
    ProviderResult,
    Severity,
    UrlAnalysisResponse,
)

# --- Reference data (small, hand-curated; a real deployment swaps these for
# licensed feeds — see limitations[] in the response for exactly where that
# swap point is). ---

KNOWN_SHORTENERS = {
    "bit.ly", "tinyurl.com", "t.co", "goo.gl", "ow.ly", "is.gd", "buff.ly",
    "cutt.ly", "rebrand.ly", "shorte.st", "s.id", "rb.gy", "tiny.cc",
}

# Brands commonly impersonated in phishing against this app's audience
# (regional banks, government portals, delivery, and global services).
KNOWN_BRAND_DOMAINS = {
    "paypal.com", "apple.com", "google.com", "microsoft.com", "whatsapp.com",
    "instagram.com", "facebook.com", "amazon.com", "netflix.com",
    "nbk.com", "kfh.com", "boubyan.com.kw", "cbk.gov.kw", "moi.gov.kw",
    "stcpay.com.sa", "sa.gov.sa", "absher.sa",
}

CREDENTIAL_HARVEST_KEYWORDS = (
    "login", "signin", "verify", "verification", "secure", "security",
    "account", "update", "confirm", "password", "reset", "unlock",
    "suspend", "billing", "invoice", "otp", "تسجيل", "تحقق", "كلمة المرور",
    "حساب", "تعليق", "تفعيل",
)

_LATIN_RE = re.compile(r"[A-Za-z]")
_ARABIC_RE = re.compile(r"[؀-ۿ]")


def _script_of(ch: str) -> str | None:
    try:
        name = unicodedata.name(ch)
    except ValueError:
        return None
    if "LATIN" in name:
        return "LATIN"
    if "CYRILLIC" in name:
        return "CYRILLIC"
    if "GREEK" in name:
        return "GREEK"
    if "ARABIC" in name:
        return "ARABIC"
    return None


def _has_homograph_risk(hostname: str) -> bool:
    """Mixed Latin + Cyrillic/Greek within the SAME label is the classic
    homograph-spoofing pattern (e.g. Cyrillic 'а' inside an otherwise-Latin
    label). Arabic mixed with Latin is common and legitimate (bilingual
    brands), so it is intentionally excluded from this check."""
    for label in hostname.split("."):
        scripts = {s for ch in label if (s := _script_of(ch)) is not None}
        if "LATIN" in scripts and ({"CYRILLIC", "GREEK"} & scripts):
            return True
    return False


def _is_ip_literal(hostname: str) -> bool:
    try:
        ipaddress.ip_address(hostname)
        return True
    except ValueError:
        return False


def _registered_domain(hostname: str) -> str:
    """Best-effort eTLD+1 without a full public-suffix list (documented
    limitation — see limitations[]). Good enough for the common two-label
    and known-cc-second-level cases this app's threat model targets."""
    labels = hostname.split(".")
    if len(labels) <= 2:
        return hostname
    two_part_cctlds = {"co", "com", "gov", "org", "net", "ac", "edu"}
    if len(labels) >= 3 and labels[-2] in two_part_cctlds:
        return ".".join(labels[-3:])
    return ".".join(labels[-2:])


def _brand_mismatch(hostname: str) -> str | None:
    """A known brand name appearing as a SUBDOMAIN label of a different
    registered domain is the classic 'paypal.com.verify-login.example.com'
    or 'paypal-com.example.net' pattern."""
    registered = _registered_domain(hostname)
    if registered in KNOWN_BRAND_DOMAINS:
        return None
    for brand in KNOWN_BRAND_DOMAINS:
        brand_name = brand.split(".")[0]
        if brand_name in hostname.replace(registered, "") or brand_name in registered.replace(
            f".{registered.split('.')[-1]}", ""
        ):
            return brand
    return None


def analyze_url(raw_url: str) -> UrlAnalysisResponse:
    evidence: list[EvidenceItem] = []
    limitations: list[str] = [
        "domain_age_check_unavailable" if not settings.domain_age_provider else None,
        "reputation_provider_unavailable" if not settings.threat_intel_provider else None,
        "public_suffix_list_not_used_registered_domain_is_heuristic",
    ]
    limitations = [item for item in limitations if item]

    candidate = raw_url.strip()
    # Only add a default scheme when there is truly no scheme at all (e.g.
    # "example.com/login"). A string like "javascript:alert(1)" or
    # "mailto:x@y.com" already has a scheme (just not "://"-shaped) and must
    # NOT be coerced into "http://javascript:alert(1)", which would corrupt
    # netloc parsing downstream.
    if not re.match(r"^[a-zA-Z][a-zA-Z0-9+.\-]*:", candidate):
        candidate = f"http://{candidate}"

    try:
        parsed = urlparse(candidate)
        hostname = parsed.hostname
        _ = parsed.port  # access eagerly so a malformed authority raises here, not later
    except ValueError:
        return _unable_to_determine(raw_url, "malformed_url_authority", limitations)

    if not hostname:
        return _unable_to_determine(raw_url, "no_hostname_present", limitations)

    hostname = hostname.lower()
    scheme = (parsed.scheme or "").lower()

    if scheme not in ("http", "https"):
        evidence.append(
            EvidenceItem(
                code="non_web_scheme",
                description_en=f"URL uses the '{scheme}' scheme, not http/https.",
                description_ar=f"يستخدم الرابط بروتوكول '{scheme}' وليس http/https.",
                weight=40,
            )
        )
    if scheme == "http":
        evidence.append(
            EvidenceItem(
                code="not_https",
                description_en="Connection is not encrypted (HTTP, not HTTPS).",
                description_ar="الاتصال غير مشفّر (HTTP وليس HTTPS).",
                weight=15,
            )
        )

    if _is_ip_literal(hostname):
        evidence.append(
            EvidenceItem(
                code="raw_ip_address",
                description_en="The link points directly to a raw IP address instead of a domain name.",
                description_ar="يشير الرابط إلى عنوان IP مباشرة بدلاً من اسم نطاق.",
                weight=35,
            )
        )

    if any(label.startswith("xn--") for label in hostname.split(".")):
        evidence.append(
            EvidenceItem(
                code="punycode_domain",
                description_en="Domain uses Punycode (internationalized domain encoding), which can visually impersonate another brand.",
                description_ar="يستخدم النطاق ترميز Punycode الذي قد يُستخدم لتقليد نطاق آخر بصريًا.",
                weight=25,
            )
        )

    if _has_homograph_risk(hostname):
        evidence.append(
            EvidenceItem(
                code="mixed_script_homograph_risk",
                description_en="Domain mixes Latin with Cyrillic/Greek characters that can look identical to a legitimate brand name.",
                description_ar="يمزج النطاق بين الأحرف اللاتينية وأحرف سيريلية/يونانية قد تبدو مطابقة لعلامة تجارية معروفة.",
                weight=45,
            )
        )

    if parsed.port and parsed.port not in (80, 443):
        evidence.append(
            EvidenceItem(
                code="suspicious_port",
                description_en=f"URL connects on non-standard port {parsed.port}.",
                description_ar=f"يتصل الرابط عبر منفذ غير معتاد رقم {parsed.port}.",
                weight=15,
            )
        )

    subdomain_labels = hostname.split(".")
    if len(subdomain_labels) >= 5:
        evidence.append(
            EvidenceItem(
                code="excessive_subdomains",
                description_en=f"Domain has an unusually high number of subdomain levels ({len(subdomain_labels)}).",
                description_ar=f"يحتوي النطاق على عدد كبير غير معتاد من المستويات الفرعية ({len(subdomain_labels)}).",
                weight=15,
            )
        )

    if hostname in KNOWN_SHORTENERS:
        evidence.append(
            EvidenceItem(
                code="url_shortener",
                description_en="This is a known URL-shortening service; the real destination is hidden until resolved.",
                description_ar="هذه خدمة اختصار روابط معروفة، والوجهة الحقيقية مخفية حتى يتم تحليلها.",
                weight=20,
            )
        )

    brand = _brand_mismatch(hostname)
    if brand is not None:
        evidence.append(
            EvidenceItem(
                code="brand_mismatch",
                description_en=f"Domain references the brand '{brand}' but is not that brand's real domain.",
                description_ar=f"يشير النطاق إلى العلامة التجارية '{brand}' لكنه ليس نطاقها الحقيقي.",
                weight=50,
            )
        )

    path_and_query = f"{parsed.path or ''}?{parsed.query or ''}".lower()
    matched_keywords = [kw for kw in CREDENTIAL_HARVEST_KEYWORDS if kw in path_and_query or kw in hostname]
    if matched_keywords:
        evidence.append(
            EvidenceItem(
                code="credential_harvesting_keywords",
                description_en="URL contains wording commonly used in credential-harvesting pages (e.g. login/verify/reset).",
                description_ar="يحتوي الرابط على كلمات شائعة في صفحات سرقة بيانات الدخول (مثل تسجيل الدخول/التحقق/إعادة التعيين).",
                weight=10 * min(len(matched_keywords), 3),
            )
        )

    redirect = resolve_redirects_safely(candidate, hostname)
    for hop in redirect.chain:
        if hop.blocked_reason and hop.blocked_reason not in (
            "outbound_requests_disabled_in_this_environment",
        ):
            evidence.append(
                EvidenceItem(
                    code="redirect_to_unsafe_destination",
                    description_en=f"A redirect in this link's chain was blocked ({hop.blocked_reason}).",
                    description_ar=f"تم حظر إعادة توجيه ضمن سلسلة هذا الرابط ({hop.blocked_reason}).",
                    weight=60,
                )
            )
    if redirect.chain[0].blocked_reason == "outbound_requests_disabled_in_this_environment":
        limitations.append("redirect_resolution_disabled_in_this_environment")
    elif redirect.truncated:
        limitations.append("redirect_chain_truncated_at_max_hops")

    provider_results = [
        ProviderResult(
            provider="threat_intelligence_default",
            available=bool(settings.threat_intel_provider),
            result=None if not settings.threat_intel_provider else "not_yet_queried",
            detail="No licensed threat-intelligence provider configured for this environment."
            if not settings.threat_intel_provider
            else None,
        ),
        ProviderResult(
            provider="domain_age_default",
            available=bool(settings.domain_age_provider),
            result=None if not settings.domain_age_provider else "not_yet_queried",
            detail="No licensed domain-age provider configured for this environment."
            if not settings.domain_age_provider
            else None,
        ),
    ]

    return _score(candidate, redirect.final_url, evidence, provider_results, limitations, redirect.chain)


def _unable_to_determine(raw_url: str, reason: str, limitations: list[str]) -> UrlAnalysisResponse:
    return UrlAnalysisResponse(
        normalized_url=raw_url,
        final_url=None,
        severity=Severity.unable_to_determine,
        confidence=0.0,
        classification=Classification.unable_to_determine,
        evidence=[
            EvidenceItem(
                code=reason,
                description_en="This link could not be parsed or analyzed.",
                description_ar="تعذّر تحليل هذا الرابط.",
                weight=0,
            )
        ],
        redirect_chain=[],
        provider_results=[],
        recommended_actions_en=[
            "Do not open this link.",
            "If you received it unexpectedly, verify with the sender through another channel.",
        ],
        recommended_actions_ar=[
            "لا تفتح هذا الرابط.",
            "إذا وصلك بشكل غير متوقع، تحقق من المُرسل عبر وسيلة أخرى.",
        ],
        analysis_timestamp=datetime.now(timezone.utc).isoformat(),
        limitations=limitations,
    )


def _score(
    normalized_url: str,
    final_url: str,
    evidence: list[EvidenceItem],
    provider_results: list[ProviderResult],
    limitations: list[str],
    redirect_chain: list,
) -> UrlAnalysisResponse:
    total_weight = sum(e.weight for e in evidence)
    # Confidence reflects how much signal we actually gathered, independent of
    # how severe that signal is — a page with zero evidence AND no provider
    # coverage is "probably fine, low confidence", not "definitely safe".
    provider_coverage = sum(1 for p in provider_results if p.available) / max(len(provider_results), 1)
    confidence = round(min(1.0, 0.35 + 0.1 * len(evidence) + 0.35 * provider_coverage), 2)

    if total_weight >= 80:
        severity = Severity.critical
    elif total_weight >= 55:
        severity = Severity.high
    elif total_weight >= 30:
        severity = Severity.medium
    elif total_weight >= 10:
        severity = Severity.low
    else:
        severity = Severity.safe

    codes = {e.code for e in evidence}
    if "brand_mismatch" in codes:
        classification = Classification.suspicious_brand_mismatch
    elif "mixed_script_homograph_risk" in codes or "punycode_domain" in codes:
        classification = Classification.suspicious_homograph
    elif "url_shortener" in codes:
        classification = Classification.suspicious_shortener
    elif "credential_harvesting_keywords" in codes:
        classification = Classification.suspicious_credential_harvesting
    elif not evidence:
        classification = Classification.benign
    else:
        classification = Classification.benign if total_weight < 10 else Classification.suspicious_credential_harvesting

    actions_en = ["Do not enter passwords or codes on this page."]
    actions_ar = ["لا تُدخل كلمات المرور أو الرموز في هذه الصفحة."]
    if severity in (Severity.high, Severity.critical):
        actions_en.insert(0, "Do not open this link.")
        actions_ar.insert(0, "لا تفتح هذا الرابط.")
    elif severity == Severity.safe:
        actions_en = ["No specific risk indicators were found, but stay cautious with unexpected links."]
        actions_ar = ["لم يتم العثور على مؤشرات خطر محددة، لكن يُنصح بالحذر مع الروابط غير المتوقعة."]

    return UrlAnalysisResponse(
        normalized_url=normalized_url,
        final_url=final_url,
        severity=severity,
        confidence=confidence,
        classification=classification,
        evidence=evidence,
        redirect_chain=redirect_chain,
        provider_results=provider_results,
        recommended_actions_en=actions_en,
        recommended_actions_ar=actions_ar,
        analysis_timestamp=datetime.now(timezone.utc).isoformat(),
        limitations=limitations,
    )
