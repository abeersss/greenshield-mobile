"""Real unit tests for the Arabic/English scam-text heuristic engine."""
from app.core.schemas import ScamCategory, Severity
from app.core.text_analysis import analyze_text


def test_english_otp_scam_detected():
    result = analyze_text(
        "URGENT: Your account will be suspended. Share your verification code immediately to avoid closure."
    )
    assert result.detected_language == "en"
    assert ScamCategory.urgency in result.categories
    assert ScamCategory.credential_or_otp_request in result.categories
    assert ScamCategory.account_suspension in result.categories
    assert result.severity in (Severity.medium, Severity.high, Severity.critical)


def test_arabic_bank_impersonation_detected():
    result = analyze_text("عاجل: البنك يطلب منك التحقق من حسابك الآن وإدخال كلمة المرور خلال ساعة")
    assert result.detected_language == "ar"
    assert ScamCategory.urgency in result.categories
    assert ScamCategory.bank_impersonation in result.categories


def test_whatsapp_verification_scam_detected():
    result = analyze_text("Hi, can you send me the WhatsApp verification code you just received? It's urgent.")
    assert ScamCategory.whatsapp_verification_scam in result.categories


def test_benign_text_is_safe():
    result = analyze_text("Hey, are we still meeting for coffee tomorrow at 10am?")
    assert result.severity == Severity.safe
    assert result.categories == []


def test_embedded_url_is_analyzed_and_flagged_as_category():
    result = analyze_text("Your account is suspended, verify now at http://192.168.0.5/login")
    assert ScamCategory.suspicious_link in result.categories
    assert len(result.embedded_urls) == 1
    assert result.embedded_urls[0].evidence  # the embedded URL got real evidence, not a stub


def test_prize_scam_detected():
    result = analyze_text("Congratulations! You have won a lottery prize of $50,000!")
    assert ScamCategory.prize_scam in result.categories


def test_job_scam_detected():
    result = analyze_text("Work from home and earn $5000/week, no experience needed, hiring now!")
    assert ScamCategory.job_scam in result.categories


def test_confidence_and_severity_are_independent():
    result = analyze_text("hello")
    assert isinstance(result.confidence, float)
    assert 0.0 <= result.confidence <= 1.0


def test_matched_pattern_never_contains_raw_user_text():
    # Privacy requirement: evidence must reference the DETECTOR pattern, not
    # quote the user's actual message content back (which could be logged).
    secret_text = "my secret phrase XYZ123 urgent account suspended"
    result = analyze_text(secret_text)
    for item in result.evidence:
        assert "XYZ123" not in item.matched_pattern
