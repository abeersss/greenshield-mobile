"""Real, rule-based Arabic/English scam-text analysis.

Pure pattern/keyword detection — no language model is involved in producing
the primary verdict, per the brief ("the rule and reputation engines must
generate the evidence first"). This module IS that rule engine; an optional
LLM explanation layer, if ever added, would only be allowed to restate this
module's evidence in plain language, never add or override it.
"""
from __future__ import annotations

import re
from datetime import datetime, timezone

from app.core.schemas import (
    ScamCategory,
    Severity,
    TextAnalysisResponse,
    TextEvidenceItem,
)
from app.core.url_analysis import analyze_url

_URL_RE = re.compile(r"(?:https?://|www\.)[^\sء-ي]+", re.IGNORECASE)
_ARABIC_RE = re.compile(r"[ء-ي]")

# Each entry: (category, [(english_pattern, arabic_pattern_or_None), ...], description_en, description_ar)
_DETECTORS: list[tuple] = [
    (
        ScamCategory.urgency,
        [r"\burgent(ly)?\b", r"\bimmediately\b", r"\bwithin\s+\d+\s*(hour|minute)s?\b", r"عاجل", r"فورا", r"خلال\s*\d+\s*(ساعة|دقيقة)"],
        "Message pressures you to act with unusual urgency.",
        "تضغط الرسالة عليك للتصرف بسرعة غير معتادة.",
    ),
    (
        ScamCategory.threats,
        [r"\baccount will be (closed|suspended|blocked|deleted)\b", r"\blegal action\b", r"سيتم (إغلاق|حظر|تعليق|حذف)", r"إجراء قانوني"],
        "Message threatens a negative consequence (account closure, legal action).",
        "تهدد الرسالة بعاقبة سلبية (إغلاق الحساب، إجراء قانوني).",
    ),
    (
        ScamCategory.credential_or_otp_request,
        [r"\bOTP\b", r"\bverification code\b", r"\bone[- ]time (code|password)\b", r"\bshare your (password|code|pin)\b", r"رمز التحقق", r"كلمة المرور", r"الرمز السري"],
        "Message asks you to share a password, PIN, or one-time verification code.",
        "تطلب الرسالة مشاركة كلمة مرور أو رقم سري أو رمز تحقق لمرة واحدة.",
    ),
    (
        ScamCategory.payment_request,
        [r"\bpay(ment)?\s+(now|immediately|fee)\b", r"\bwire transfer\b", r"\bsend money\b", r"ادفع", r"حوالة", r"رسوم"],
        "Message requests a payment or money transfer.",
        "تطلب الرسالة دفع مبلغ أو تحويل أموال.",
    ),
    (
        ScamCategory.bank_impersonation,
        [r"\b(bank|nbk|kfh|boubyan)\b.{0,30}\b(verify|update|suspend)", r"البنك.{0,30}(تحقق|تحديث|تعليق)"],
        "Message impersonates a bank asking to verify or update account details.",
        "تنتحل الرسالة صفة بنك وتطلب التحقق من الحساب أو تحديثه.",
    ),
    (
        ScamCategory.government_impersonation,
        [r"\b(ministry|government|immigration|customs)\b.{0,30}\b(fine|fee|penalty|violation)", r"(وزارة|الهيئة|الجوازات|الجمارك).{0,30}(غرامة|رسوم|مخالفة)"],
        "Message impersonates a government authority regarding a fine or violation.",
        "تنتحل الرسالة صفة جهة حكومية بخصوص غرامة أو مخالفة.",
    ),
    (
        ScamCategory.delivery_scam,
        [r"\b(package|parcel|shipment)\b.{0,30}\b(customs|fee|held|delivery failed)", r"(طرد|شحنة).{0,30}(جمارك|رسوم|تسليم)"],
        "Message claims a package/delivery issue requiring a fee or link click.",
        "تدعي الرسالة وجود مشكلة في شحنة أو طرد تتطلب دفع رسوم أو النقر على رابط.",
    ),
    (
        ScamCategory.job_scam,
        [r"\bwork from home\b.{0,30}\b(earn|salary|\$)", r"\bhiring\b.{0,20}\bno experience\b", r"عمل من المنزل", r"وظيفة.{0,20}دخل"],
        "Message offers an unusually easy job with high pay for little effort.",
        "تعرض الرسالة وظيفة سهلة بدخل مرتفع مقابل جهد قليل.",
    ),
    (
        ScamCategory.investment_scam,
        [r"\bdouble your (money|investment)\b", r"\bguaranteed (return|profit)\b", r"\bcrypto\b.{0,20}\bopportunity\b", r"ضاعف (أموالك|استثمارك)", r"عائد مضمون"],
        "Message promises guaranteed or unusually high investment returns.",
        "تعد الرسالة بعوائد استثمارية مضمونة أو مرتفعة بشكل غير معتاد.",
    ),
    (
        ScamCategory.prize_scam,
        [r"\byou('ve| have) won\b", r"\bcongratulations\b.{0,20}\b(prize|winner|lottery)\b", r"لقد فزت", r"مبروك.{0,20}(جائزة|فائز)"],
        "Message claims you won a prize or lottery you never entered.",
        "تدعي الرسالة فوزك بجائزة أو يانصيب لم تشارك فيه.",
    ),
    (
        ScamCategory.account_suspension,
        [r"\byour account (has been|will be) (suspended|limited|restricted)\b", r"تم تعليق حسابك", r"سيتم تقييد حسابك"],
        "Message claims your account has been or will be suspended.",
        "تدعي الرسالة أن حسابك تم أو سيتم تعليقه.",
    ),
    (
        ScamCategory.whatsapp_verification_scam,
        [r"\bwhatsapp\b.{0,30}\b(verification|code)\b", r"واتساب.{0,30}(رمز|تحقق)"],
        "Message references a WhatsApp verification code — a common account-takeover scam.",
        "تشير الرسالة إلى رمز تحقق واتساب، وهو أسلوب شائع للاستيلاء على الحساب.",
    ),
]


def _detect_language(text: str) -> str:
    arabic_chars = len(_ARABIC_RE.findall(text))
    return "ar" if arabic_chars > len(text) * 0.15 else "en"


def analyze_text(text: str, language_hint: str | None = None) -> TextAnalysisResponse:
    detected_language = language_hint if language_hint in ("ar", "en") else _detect_language(text)

    evidence: list[TextEvidenceItem] = []
    categories: list[ScamCategory] = []
    lowered = text  # keep original case for Arabic; patterns are case-insensitive for Latin below

    for category, patterns, desc_en, desc_ar in _DETECTORS:
        for pattern in patterns:
            if re.search(pattern, lowered, re.IGNORECASE):
                evidence.append(
                    TextEvidenceItem(
                        category=category,
                        description_en=desc_en,
                        description_ar=desc_ar,
                        matched_pattern=pattern,
                    )
                )
                categories.append(category)
                break  # one hit per category is enough evidence; avoid double-counting

    urls_found = _URL_RE.findall(text)
    embedded_results = [analyze_url(u) for u in urls_found[:5]]  # cap to avoid abuse via huge paste
    if urls_found:
        categories.append(ScamCategory.suspicious_link)
        evidence.append(
            TextEvidenceItem(
                category=ScamCategory.suspicious_link,
                description_en=f"Message contains {len(urls_found)} link(s); each was analyzed separately.",
                description_ar=f"تحتوي الرسالة على {len(urls_found)} رابط/روابط، وتم تحليل كل منها بشكل منفصل.",
                matched_pattern="embedded_url",
            )
        )

    weight = len(evidence) * 15 + sum(
        30 for r in embedded_results if r.severity in (Severity.high, Severity.critical)
    )
    if weight >= 75:
        severity = Severity.critical
    elif weight >= 45:
        severity = Severity.high
    elif weight >= 20:
        severity = Severity.medium
    elif weight > 0:
        severity = Severity.low
    else:
        severity = Severity.safe

    confidence = round(min(1.0, 0.3 + 0.12 * len(evidence)), 2)

    if severity in (Severity.high, Severity.critical):
        actions_en = ["Do not click any links or reply.", "Do not share passwords, PINs, or verification codes.", "Verify with the organization directly using a number you already trust."]
        actions_ar = ["لا تنقر على أي رابط ولا ترد على الرسالة.", "لا تشارك كلمات المرور أو الرموز السرية أو رموز التحقق.", "تحقق من الجهة مباشرة عبر رقم تثق به مسبقًا."]
    elif severity == Severity.safe:
        actions_en = ["No specific scam indicators were found in this message."]
        actions_ar = ["لم يتم العثور على مؤشرات احتيال محددة في هذه الرسالة."]
    else:
        actions_en = ["Be cautious. Avoid sharing personal or financial information based on this message alone."]
        actions_ar = ["كن حذرًا. تجنب مشاركة معلومات شخصية أو مالية بناءً على هذه الرسالة وحدها."]

    return TextAnalysisResponse(
        detected_language=detected_language,
        severity=severity,
        confidence=confidence,
        categories=sorted(set(categories), key=lambda c: c.value),
        evidence=evidence,
        embedded_urls=embedded_results,
        recommended_actions_en=actions_en,
        recommended_actions_ar=actions_ar,
        analysis_timestamp=datetime.now(timezone.utc).isoformat(),
        limitations=[
            "keyword_and_pattern_based_detection_only_no_ml_classifier_yet",
            "arabic_dialect_coverage_is_limited_to_msa_and_common_gulf_phrasing",
        ],
    )
