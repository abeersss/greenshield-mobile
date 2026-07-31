import "dart:convert";

import "package:http/http.dart" as http;

import "../config/app_config.dart";
import "models.dart";
import "repositories.dart";

/// Real implementation of [ProtectRepository]. Calls the staging/production
/// analysis-api (services/analysis-api) over HTTP — no hard-coded verdicts,
/// no local branching on a demo scenario. Every [ScanFinding] this returns
/// has `isSimulated: false`.
///
/// `scanSharedFile` has no backend endpoint yet (file-analysis is a
/// documented follow-up, not part of this milestone's ten Workstreams for
/// the URL/text path) — it throws rather than silently returning a fake
/// result, matching `RepositoryProvider`'s policy for out-of-scope features.
class RealProtectRepository implements ProtectRepository {
  final http.Client _client;
  RealProtectRepository({http.Client? client}) : _client = client ?? http.Client();

  Uri _uri(String path) => Uri.parse("${AppConfig.analysisApiBaseUrl}$path");

  @override
  Future<ScanFinding> scanUrl(String input, DemoScenario scenario) => _analyzeUrl(input);

  @override
  Future<ScanFinding> scanQrPayload(String input, DemoScenario scenario) => _analyzeUrl(input);

  @override
  Future<ScanFinding> analyzeSms(String input, DemoScenario scenario) => _analyzeText(input);

  @override
  Future<ScanFinding> analyzeEmail(String input, DemoScenario scenario) => _analyzeText(input);

  @override
  Future<ScanFinding> scanSharedFile(String fileName, DemoScenario scenario) {
    throw UnimplementedError(
      "File analysis has no real backend endpoint yet (POST /v1/analyze/file "
      "is not implemented in services/analysis-api for this milestone). "
      "Refusing to fabricate a scan result for '$fileName'.",
    );
  }

  Future<ScanFinding> _analyzeUrl(String rawUrl) async {
    final response = await _client
        .post(_uri("/v1/analyze/url"), headers: const {"Content-Type": "application/json"}, body: jsonEncode({"url": rawUrl}))
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      return _networkErrorFinding(response.statusCode);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return _findingFromUrlAnalysis(body);
  }

  Future<ScanFinding> _analyzeText(String rawText) async {
    final response = await _client
        .post(_uri("/v1/analyze/text"), headers: const {"Content-Type": "application/json"}, body: jsonEncode({"text": rawText}))
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      return _networkErrorFinding(response.statusCode);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return _findingFromTextAnalysis(body);
  }

  ScanFinding _findingFromUrlAnalysis(Map<String, dynamic> body) {
    final evidenceList = (body["evidence"] as List).cast<Map<String, dynamic>>();
    final redirectChain = (body["redirect_chain"] as List).cast<Map<String, dynamic>>();
    final limitations = (body["limitations"] as List).cast<String>();
    return ScanFinding(
      id: body["normalized_url"] as String? ?? "unknown",
      title: const Bi("Link analysis result", "نتيجة تحليل الرابط"),
      risk: _riskFromSeverity(body["severity"] as String),
      confidence: _confidenceFromScore((body["confidence"] as num).toDouble()),
      evidence: evidenceList
          .map((e) => Bi(e["description_en"] as String, e["description_ar"] as String))
          .toList(),
      redirects: redirectChain
          .map((r) => Bi(
                r["blocked_reason"] != null ? "${r["url"]} (blocked: ${r["blocked_reason"]})" : r["url"] as String,
                r["blocked_reason"] != null ? "${r["url"]} (تم الحظر: ${r["blocked_reason"]})" : r["url"] as String,
              ))
          .toList(),
      domainSignals: limitations.map((l) => Bi(_limitationEn(l), _limitationAr(l))).toList(),
      recommendedAction: Bi(
        (body["recommended_actions_en"] as List).cast<String>().join(" "),
        (body["recommended_actions_ar"] as List).cast<String>().join(" "),
      ),
      isSimulated: false,
    );
  }

  ScanFinding _findingFromTextAnalysis(Map<String, dynamic> body) {
    final evidenceList = (body["evidence"] as List).cast<Map<String, dynamic>>();
    final limitations = (body["limitations"] as List).cast<String>();
    return ScanFinding(
      id: "text-${body["analysis_timestamp"]}",
      title: const Bi("Message analysis result", "نتيجة تحليل الرسالة"),
      risk: _riskFromSeverity(body["severity"] as String),
      confidence: _confidenceFromScore((body["confidence"] as num).toDouble()),
      evidence: evidenceList
          .map((e) => Bi(e["description_en"] as String, e["description_ar"] as String))
          .toList(),
      redirects: const [],
      domainSignals: limitations.map((l) => Bi(_limitationEn(l), _limitationAr(l))).toList(),
      recommendedAction: Bi(
        (body["recommended_actions_en"] as List).cast<String>().join(" "),
        (body["recommended_actions_ar"] as List).cast<String>().join(" "),
      ),
      isSimulated: false,
    );
  }

  ScanFinding _networkErrorFinding(int statusCode) {
    return ScanFinding(
      id: "network-error-$statusCode",
      title: const Bi("Could not complete analysis", "تعذّر إكمال التحليل"),
      risk: RiskLevel.unableToDetermine,
      confidence: ConfidenceLevel.low,
      evidence: [
        Bi(
          "The analysis service returned an unexpected response (HTTP $statusCode).",
          "أعادت خدمة التحليل استجابة غير متوقعة (HTTP $statusCode).",
        ),
      ],
      recommendedAction: const Bi(
        "Check your connection and try again. Treat this link/message with caution until it can be analyzed.",
        "تحقق من اتصالك وحاول مرة أخرى. تعامل مع هذا الرابط/الرسالة بحذر حتى يتم تحليله.",
      ),
      isSimulated: false,
    );
  }

  static RiskLevel _riskFromSeverity(String severity) {
    switch (severity) {
      case "safe":
        return RiskLevel.safe;
      case "low":
        return RiskLevel.lowConcern;
      case "medium":
        return RiskLevel.suspicious;
      case "high":
      case "critical":
        // Deliberately never RiskLevel.confirmedMalicious — GreenShield is a
        // heuristic advisor, not an antivirus engine making definitive
        // malware claims, even against real analysis results.
        return RiskLevel.high;
      default:
        return RiskLevel.unableToDetermine;
    }
  }

  static ConfidenceLevel _confidenceFromScore(double score) {
    if (score >= 0.75) return ConfidenceLevel.high;
    if (score >= 0.4) return ConfidenceLevel.medium;
    return ConfidenceLevel.low;
  }

  static String _limitationEn(String code) => _limitationText[code]?.$1 ?? code.replaceAll("_", " ");
  static String _limitationAr(String code) => _limitationText[code]?.$2 ?? code.replaceAll("_", " ");

  static const Map<String, (String, String)> _limitationText = {
    "domain_age_check_unavailable": (
      "Domain-age information isn't available yet (no licensed provider configured).",
      "معلومات عمر النطاق غير متاحة حاليًا (لا يوجد مزود مرخّص).",
    ),
    "reputation_provider_unavailable": (
      "Reputation-database information isn't available yet (no licensed provider configured).",
      "معلومات قاعدة السمعة غير متاحة حاليًا (لا يوجد مزود مرخّص).",
    ),
    "public_suffix_list_not_used_registered_domain_is_heuristic": (
      "Domain-ownership grouping uses a simplified method, not the full public suffix list.",
      "يستخدم تجميع ملكية النطاق طريقة مبسطة وليس القائمة الكاملة للنطاقات العامة.",
    ),
    "redirect_resolution_disabled_in_this_environment": (
      "Redirect-chain checking is disabled in this environment.",
      "التحقق من سلسلة إعادة التوجيه معطّل في هذه البيئة.",
    ),
    "redirect_chain_truncated_at_max_hops": (
      "The redirect chain was long and only the first few hops were checked.",
      "كانت سلسلة إعادة التوجيه طويلة وتم التحقق من القفزات الأولى فقط.",
    ),
    "keyword_and_pattern_based_detection_only_no_ml_classifier_yet": (
      "This result is based on keyword/pattern rules only, not a machine-learning model.",
      "تعتمد هذه النتيجة على قواعد الكلمات المفتاحية والأنماط فقط، وليس نموذج تعلم آلي.",
    ),
    "arabic_dialect_coverage_is_limited_to_msa_and_common_gulf_phrasing": (
      "Arabic detection covers Modern Standard Arabic and common Gulf phrasing; other dialects may be missed.",
      "يغطي الكشف العربي اللغة الفصحى وبعض العبارات الخليجية الشائعة؛ قد لا يتم رصد لهجات أخرى.",
    ),
  };
}
