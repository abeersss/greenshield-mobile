import "../config/flavor.dart";
import "models.dart";
import "real_clean_repository.dart";
import "real_protect_repository.dart";

/// Repository pattern for the whole prototype.
///
/// Every screen talks ONLY to these abstract interfaces, never to a
/// concrete data source directly. Today the only implementations are the
/// `Mock*Repository` classes below, which return canned data from memory
/// with a short artificial delay (to exercise real async/loading-state UI
/// code paths). When a real backend is wired up later (Firebase or the
/// zero-cost alternative the product owner asked about — see
/// docs/product/sprint-log.md), a `Remote*Repository` implementing these
/// same interfaces can be swapped in via `RepositoryProvider` without
/// touching a single screen.
const _networkDelay = Duration(milliseconds: 450);

abstract class CleanRepository {
  Future<List<PhotoGroup>> getDuplicatePhotoGroups(DemoScenario scenario);
  Future<List<PhotoGroup>> getSimilarPhotoGroups(DemoScenario scenario);
  Future<List<ContactPair>> getDuplicateContacts(DemoScenario scenario);
  /// [inactivityDays] is the inactivity-period filter (7/30/60/90/180, or a
  /// user-entered custom value) — Real* implementations pass this straight
  /// through to Android's UsageStatsManager query window; Mock* ignores it
  /// and returns the same fixed demo dataset regardless.
  Future<List<UnusedApp>> getUnusedApps(DemoScenario scenario, {int inactivityDays = 30});
}

abstract class ProtectRepository {
  Future<ScanFinding> scanUrl(String input, DemoScenario scenario);
  Future<ScanFinding> scanQrPayload(String input, DemoScenario scenario);
  Future<ScanFinding> analyzeSms(String input, DemoScenario scenario);
  Future<ScanFinding> analyzeEmail(String input, DemoScenario scenario);
  Future<ScanFinding> scanSharedFile(String fileName, DemoScenario scenario);
}

abstract class WhatsAppRepository {
  Future<List<LinkedDevice>> getLinkedDevices(DemoScenario scenario);
  Future<bool> getTwoStepVerificationEnabled(DemoScenario scenario);
  Future<bool> getBackupEncryptionEnabled(DemoScenario scenario);
  Future<ScanFinding> checkSuspiciousLink(String input, DemoScenario scenario);
}

abstract class NotificationsRepository {
  Future<List<NotificationItem>> getNotifications(DemoScenario scenario);
}

abstract class SafetyScoreRepository {
  Future<int> getScore(DemoScenario scenario);
  Future<List<SafetyScoreBreakdownItem>> getBreakdown(DemoScenario scenario);
}

// ---------------------------------------------------------------------------
// Mock implementations. Every finding here is `isSimulated: true` and every
// piece of returned data is labeled as demo content in the models above.
// ---------------------------------------------------------------------------

class MockCleanRepository implements CleanRepository {
  @override
  Future<List<PhotoGroup>> getDuplicatePhotoGroups(DemoScenario scenario) async {
    await Future.delayed(_networkDelay);
    if (scenario == DemoScenario.allSafe) return [];
    final groups = [
      const PhotoGroup(
        id: "grp1",
        estimatedSavings: "24.6 MB",
        photos: [
          PhotoItem(id: "p1", label: "IMG_2041.jpg", sizeLabel: "8.2 MB", isBest: true),
          PhotoItem(id: "p2", label: "IMG_2042.jpg", sizeLabel: "8.1 MB"),
          PhotoItem(id: "p3", label: "IMG_2043.jpg", sizeLabel: "8.3 MB"),
        ],
      ),
      const PhotoGroup(
        id: "grp2",
        estimatedSavings: "11.4 MB",
        photos: [
          PhotoItem(id: "p4", label: "WhatsApp Image 2026-07-11.jpg", sizeLabel: "5.7 MB", isBest: true),
          PhotoItem(id: "p5", label: "WhatsApp Image 2026-07-11 (1).jpg", sizeLabel: "5.7 MB"),
        ],
      ),
    ];
    if (scenario == DemoScenario.duplicatePhotosFound) {
      groups.add(
        const PhotoGroup(
          id: "grp3",
          estimatedSavings: "38.9 MB",
          photos: [
            PhotoItem(id: "p6", label: "IMG_2090.jpg", sizeLabel: "9.8 MB", isBest: true),
            PhotoItem(id: "p7", label: "IMG_2091.jpg", sizeLabel: "9.7 MB"),
            PhotoItem(id: "p8", label: "IMG_2092.jpg", sizeLabel: "9.7 MB"),
            PhotoItem(id: "p9", label: "IMG_2093.jpg", sizeLabel: "9.7 MB"),
          ],
        ),
      );
    }
    return groups;
  }

  @override
  Future<List<PhotoGroup>> getSimilarPhotoGroups(DemoScenario scenario) async {
    await Future.delayed(_networkDelay);
    if (scenario == DemoScenario.allSafe) return [];
    return const [
      PhotoGroup(
        id: "sim1",
        estimatedSavings: "6.3 MB",
        photos: [
          PhotoItem(id: "s1", label: "Burst_014.jpg", sizeLabel: "3.1 MB", isBest: true),
          PhotoItem(id: "s2", label: "Burst_015.jpg", sizeLabel: "3.2 MB"),
        ],
      ),
      PhotoGroup(
        id: "sim2",
        estimatedSavings: "4.0 MB",
        photos: [
          PhotoItem(id: "s3", label: "Screenshot_2026-06-02.png", sizeLabel: "2.0 MB", isBest: true),
          PhotoItem(id: "s4", label: "Screenshot_2026-06-02-2.png", sizeLabel: "2.0 MB"),
        ],
      ),
    ];
  }

  @override
  Future<List<ContactPair>> getDuplicateContacts(DemoScenario scenario) async {
    await Future.delayed(_networkDelay);
    if (scenario == DemoScenario.allSafe) return [];
    final pairs = [
      const ContactPair(
        id: "c1",
        nameA: "Ahmed Al-Otaibi",
        phoneA: "+966 5X XXX 1122",
        nameB: "Ahmad Otaibi",
        phoneB: "+966 5X XXX 1122",
        mergePreviewNote: const Bi(
          "Same phone number, similar name spelling — likely the same person.",
          "نفس رقم الهاتف مع اختلاف بسيط في تهجئة الاسم — على الأرجح نفس الشخص.",
        ),
      ),
    ];
    if (scenario == DemoScenario.duplicateContactsFound) {
      pairs.add(
        const ContactPair(
          id: "c2",
          nameA: "Sara M.",
          phoneA: "+966 5X XXX 7788",
          nameB: "Sara Mohammed",
          phoneB: "+966 5X XXX 7788",
          mergePreviewNote: const Bi(
            "Identical phone number, one contact has an email address the other is missing.",
            "نفس رقم الهاتف تمامًا، وأحد جهات الاتصال يحتوي على بريد إلكتروني غير موجود في الأخرى.",
          ),
        ),
      );
      pairs.add(
        const ContactPair(
          id: "c3",
          nameA: "Khalid Trading Co.",
          phoneA: "+966 1X XXX 4400",
          nameB: "Khalid Trading",
          phoneB: "+966 1X XXX 4400",
          mergePreviewNote: const Bi(
            "Business contact saved twice under slightly different names.",
            "جهة اتصال تجارية محفوظة مرتين بأسماء مختلفة قليلاً.",
          ),
        ),
      );
    }
    return pairs;
  }

  @override
  Future<List<UnusedApp>> getUnusedApps(DemoScenario scenario, {int inactivityDays = 30}) async {
    await Future.delayed(_networkDelay);
    if (scenario == DemoScenario.allSafe) {
      return const [
        UnusedApp(
          id: "u1",
          name: "Old Flashlight",
          lastUsedLabel: "94 days ago",
          storageLabel: "42 MB",
          permissionRisk: RiskLevel.lowConcern,
          riskyPermissions: [Bi("Camera", "الكاميرا")],
        ),
      ];
    }
    final apps = [
      const UnusedApp(
        id: "u1",
        name: "Old Flashlight",
        lastUsedLabel: "94 days ago",
        storageLabel: "42 MB",
        permissionRisk: RiskLevel.lowConcern,
        riskyPermissions: [Bi("Camera", "الكاميرا")],
      ),
      const UnusedApp(
        id: "u2",
        name: "QR Coupon Scanner Pro",
        lastUsedLabel: "212 days ago",
        storageLabel: "88 MB",
        permissionRisk: RiskLevel.suspicious,
        riskyPermissions: [
          Bi("Contacts", "جهات الاتصال"),
          Bi("SMS", "الرسائل النصية"),
          Bi("Device admin", "صلاحيات إدارة الجهاز"),
        ],
      ),
    ];
    if (scenario == DemoScenario.riskyUnusedApp) {
      apps.add(
        const UnusedApp(
          id: "u3",
          name: "Free Wallpapers HD 2024",
          lastUsedLabel: "301 days ago",
          storageLabel: "156 MB",
          permissionRisk: RiskLevel.high,
          riskyPermissions: [
            Bi("Accessibility Service", "خدمة إمكانية الوصول"),
            Bi("Draw over other apps", "الرسم فوق التطبيقات الأخرى"),
            Bi("Read notifications", "قراءة الإشعارات"),
          ],
        ),
      );
    }
    return apps;
  }
}

class MockProtectRepository implements ProtectRepository {
  Future<ScanFinding> _delay(ScanFinding f) async {
    await Future.delayed(_networkDelay);
    return f;
  }

  @override
  Future<ScanFinding> scanUrl(String input, DemoScenario scenario) {
    if (scenario == DemoScenario.suspiciousPhishingLink) {
      return _delay(ScanFinding(
        id: "url-phish",
        title: Bi("Result for: $input", "نتيجة الفحص لـ: $input"),
        risk: RiskLevel.high,
        confidence: ConfidenceLevel.high,
        evidence: const [
          Bi("Domain registered 6 days ago", "تم تسجيل النطاق قبل 6 أيام فقط"),
          Bi("Look-alike of a well-known bank's login page", "يقلّد صفحة تسجيل دخول بنك معروف"),
          Bi("Requests a one-time password on the first screen", "يطلب رمز التحقق لمرة واحدة من أول شاشة"),
        ],
        redirects: const [
          Bi("bit.ly/xxxxx → secure-verify-account.tk → final phishing page", "bit.ly/xxxxx ← secure-verify-account.tk ← الصفحة النهائية للتصيّد"),
        ],
        domainSignals: const [
          Bi("Free .tk domain, no organization validation", "نطاق مجاني .tk بدون توثيق للمؤسسة"),
          Bi("No matching certificate transparency history", "لا يوجد سجل شهادات موثوق مطابق"),
        ],
        recommendedAction: const Bi(
          "Do not enter any information. Close the page and report it from the Report tab.",
          "لا تُدخل أي معلومات. أغلق الصفحة وأبلغ عنها من تبويب البلاغ.",
        ),
      ));
    }
    return _delay(ScanFinding(
      id: "url-safe",
      title: Bi("Result for: $input", "نتيجة الفحص لـ: $input"),
      risk: RiskLevel.safe,
      confidence: ConfidenceLevel.high,
      evidence: const [
        Bi("Domain registered over 8 years ago", "النطاق مسجّل منذ أكثر من 8 سنوات"),
        Bi("Matches the organization's known official domain", "يطابق النطاق الرسمي المعروف للمؤسسة"),
      ],
      domainSignals: const [Bi("Valid, long-standing TLS certificate", "شهادة أمان صالحة وطويلة الأمد")],
      recommendedAction: const Bi("No action needed.", "لا يلزم اتخاذ أي إجراء."),
    ));
  }

  @override
  Future<ScanFinding> scanQrPayload(String input, DemoScenario scenario) {
    if (scenario == DemoScenario.suspiciousPhishingLink) {
      return _delay(ScanFinding(
        id: "qr-phish",
        title: Bi("QR code content: $input", "محتوى رمز QR: $input"),
        risk: RiskLevel.suspicious,
        confidence: ConfidenceLevel.medium,
        evidence: const [
          Bi("QR points to a URL shortener, not a direct site", "يشير الرمز إلى مختصر روابط وليس موقعًا مباشرًا"),
          Bi("Shortener destination changed twice in the last hour", "تغيّرت وجهة المختصر مرتين خلال الساعة الأخيرة"),
        ],
        recommendedAction: const Bi(
          "Avoid scanning QR codes from unverified flyers or stickers placed over official ones.",
          "تجنّب مسح رموز QR من ملصقات غير موثوقة أو ملصقات فوق رموز رسمية.",
        ),
      ));
    }
    return _delay(ScanFinding(
      id: "qr-safe",
      title: Bi("QR code content: $input", "محتوى رمز QR: $input"),
      risk: RiskLevel.safe,
      confidence: ConfidenceLevel.high,
      evidence: const [Bi("Direct link to a recognized domain", "رابط مباشر إلى نطاق معروف")],
      recommendedAction: const Bi("No action needed.", "لا يلزم اتخاذ أي إجراء."),
    ));
  }

  @override
  Future<ScanFinding> analyzeSms(String input, DemoScenario scenario) {
    if (scenario == DemoScenario.suspiciousSms) {
      return _delay(const ScanFinding(
        id: "sms-scam",
        title: const Bi("SMS analysis", "تحليل الرسالة النصية"),
        risk: RiskLevel.high,
        confidence: ConfidenceLevel.high,
        evidence: const [
          Bi('Claims your package is "held at customs" with a payment link', "يدّعي أن طردك \"محتجز في الجمارك\" مع رابط دفع"),
          Bi("Sender is a regular mobile number, not a shipping company shortcode", "المرسل رقم جوال عادي وليس رمز شركة شحن رسمي"),
          Bi("Creates urgency: '2 hours left'", "يخلق شعورًا بالإلحاح: \"تبقّت ساعتان فقط\""),
        ],
        recommendedAction: const Bi(
          "Do not tap the link or enter payment details. Delete the message and block the sender.",
          "لا تضغط على الرابط ولا تُدخل بيانات الدفع. احذف الرسالة وحظر المُرسل.",
        ),
      ));
    }
    return _delay(const ScanFinding(
      id: "sms-safe",
      title: Bi("SMS analysis", "تحليل الرسالة النصية"),
      risk: RiskLevel.safe,
      confidence: ConfidenceLevel.medium,
      evidence: [Bi("No suspicious links or urgency language detected", "لم يتم رصد روابط مشبوهة أو لغة استعجال")],
      recommendedAction: Bi("No action needed.", "لا يلزم اتخاذ أي إجراء."),
    ));
  }

  @override
  Future<ScanFinding> analyzeEmail(String input, DemoScenario scenario) {
    if (scenario == DemoScenario.suspiciousPhishingLink || scenario == DemoScenario.suspiciousSms) {
      return _delay(const ScanFinding(
        id: "email-scam",
        title: Bi("Email analysis", "تحليل البريد الإلكتروني"),
        risk: RiskLevel.suspicious,
        confidence: ConfidenceLevel.medium,
        evidence: [
          Bi('Sender display name says "Support Team" but the address is a free webmail domain', "اسم المرسل الظاهر \"فريق الدعم\" لكن العنوان من نطاق بريد مجاني"),
          Bi("Attachment is a .html file disguised as an invoice", "المرفق ملف .html متنكر في هيئة فاتورة"),
        ],
        recommendedAction: Bi(
          "Do not open the attachment. Verify with the company through its official website instead.",
          "لا تفتح المرفق. تحقق من الأمر عبر الموقع الرسمي للشركة بدلاً من ذلك.",
        ),
      ));
    }
    return _delay(const ScanFinding(
      id: "email-safe",
      title: Bi("Email analysis", "تحليل البريد الإلكتروني"),
      risk: RiskLevel.safe,
      confidence: ConfidenceLevel.medium,
      evidence: [Bi("Sender domain matches previous legitimate correspondence", "نطاق المرسل يطابق مراسلات سابقة موثوقة")],
      recommendedAction: Bi("No action needed.", "لا يلزم اتخاذ أي إجراء."),
    ));
  }

  @override
  Future<ScanFinding> scanSharedFile(String fileName, DemoScenario scenario) {
    if (scenario == DemoScenario.potentialMaliciousFile) {
      return _delay(ScanFinding(
        id: "file-risky",
        title: Bi("File: $fileName", "الملف: $fileName"),
        risk: RiskLevel.high,
        confidence: ConfidenceLevel.medium,
        evidence: const [
          Bi("File extension is disguised (name ends in .jpg.apk)", "امتداد الملف متنكر (الاسم ينتهي بـ .jpg.apk)"),
          Bi("Shared via an unknown WhatsApp group, not a known contact", "تمت مشاركته عبر مجموعة واتساب غير معروفة وليس جهة اتصال موثوقة"),
        ],
        recommendedAction: const Bi(
          "Do not open or install this file. Delete it from the chat.",
          "لا تفتح أو تُثبّت هذا الملف. احذفه من المحادثة.",
        ),
      ));
    }
    return _delay(ScanFinding(
      id: "file-safe",
      title: Bi("File: $fileName", "الملف: $fileName"),
      risk: RiskLevel.safe,
      confidence: ConfidenceLevel.medium,
      evidence: const [Bi("File type matches its extension, shared by a known contact", "نوع الملف مطابق لامتداده وتمت مشاركته من جهة اتصال معروفة")],
      recommendedAction: const Bi("No action needed.", "لا يلزم اتخاذ أي إجراء."),
    ));
  }
}

class MockWhatsAppRepository implements WhatsAppRepository {
  @override
  Future<List<LinkedDevice>> getLinkedDevices(DemoScenario scenario) async {
    await Future.delayed(_networkDelay);
    final devices = [
      const LinkedDevice(
        id: "d1",
        name: "Chrome · Windows",
        location: Bi("Riyadh, Saudi Arabia", "الرياض، السعودية"),
        lastActiveLabel: "Active now",
        isTrusted: true,
      ),
      const LinkedDevice(
        id: "d2",
        name: "WhatsApp Desktop",
        location: Bi("Riyadh, Saudi Arabia", "الرياض، السعودية"),
        lastActiveLabel: "3 hours ago",
        isTrusted: true,
      ),
    ];
    if (scenario == DemoScenario.unknownWhatsAppDevice) {
      devices.add(
        const LinkedDevice(
          id: "d3",
          name: "Chrome · Linux",
          location: Bi("Unknown location (VPN detected)", "موقع غير معروف (تم رصد VPN)"),
          lastActiveLabel: "2 minutes ago",
          isTrusted: false,
        ),
      );
    }
    return devices;
  }

  @override
  Future<bool> getTwoStepVerificationEnabled(DemoScenario scenario) async {
    await Future.delayed(_networkDelay);
    return scenario != DemoScenario.unknownWhatsAppDevice;
  }

  @override
  Future<bool> getBackupEncryptionEnabled(DemoScenario scenario) async {
    await Future.delayed(_networkDelay);
    return scenario != DemoScenario.unknownWhatsAppDevice;
  }

  @override
  Future<ScanFinding> checkSuspiciousLink(String input, DemoScenario scenario) async {
    final protectRepo = MockProtectRepository();
    return protectRepo.scanUrl(input, scenario);
  }
}

class MockNotificationsRepository implements NotificationsRepository {
  @override
  Future<List<NotificationItem>> getNotifications(DemoScenario scenario) async {
    await Future.delayed(_networkDelay);
    final items = <NotificationItem>[
      const NotificationItem(
        id: "n1",
        title: Bi("Weekly safety check complete", "اكتمل فحص الأمان الأسبوعي"),
        body: Bi("Your simulated safety score was recalculated.", "تمت إعادة حساب درجة الأمان التجريبية الخاصة بك."),
        timeLabel: "Today, 09:12",
        severity: RiskLevel.safe,
      ),
      const NotificationItem(
        id: "n2",
        title: Bi("Time to review WhatsApp Linked Devices", "حان وقت مراجعة أجهزة واتساب المرتبطة"),
        body: Bi("It's been a while since your last review.", "مضى وقت منذ آخر مراجعة قمت بها."),
        timeLabel: "Yesterday, 18:40",
        severity: RiskLevel.lowConcern,
      ),
    ];
    if (scenario == DemoScenario.suspiciousPhishingLink) {
      items.insert(
        0,
        const NotificationItem(
          id: "n0",
          title: Bi("Suspicious link detected (simulated)", "تم رصد رابط مشبوه (محاكاة)"),
          body: Bi("A phishing-style link was flagged in your last scan.", "تم رصد رابط بأسلوب تصيّد في آخر عملية فحص."),
          timeLabel: "Today, 11:03",
          severity: RiskLevel.high,
        ),
      );
    }
    if (scenario == DemoScenario.unknownWhatsAppDevice) {
      items.insert(
        0,
        const NotificationItem(
          id: "n-wa",
          title: Bi("Unknown device linked to WhatsApp (simulated)", "جهاز غير معروف مرتبط بواتساب (محاكاة)"),
          body: Bi("Review your Linked Devices list now.", "راجع قائمة الأجهزة المرتبطة الآن."),
          timeLabel: "Today, 08:55",
          severity: RiskLevel.high,
        ),
      );
    }
    return items;
  }
}

class MockSafetyScoreRepository implements SafetyScoreRepository {
  @override
  Future<int> getScore(DemoScenario scenario) async {
    await Future.delayed(_networkDelay);
    switch (scenario) {
      case DemoScenario.allSafe:
        return 96;
      case DemoScenario.duplicatePhotosFound:
      case DemoScenario.duplicateContactsFound:
        return 84;
      case DemoScenario.suspiciousSms:
      case DemoScenario.unknownWhatsAppDevice:
        return 58;
      case DemoScenario.suspiciousPhishingLink:
      case DemoScenario.riskyUnusedApp:
      case DemoScenario.potentialMaliciousFile:
        return 41;
    }
  }

  @override
  Future<List<SafetyScoreBreakdownItem>> getBreakdown(DemoScenario scenario) async {
    await Future.delayed(_networkDelay);
    final score = await getScore(scenario);
    return [
      SafetyScoreBreakdownItem(label: const Bi("Device cleanliness", "نظافة الجهاز"), points: score >= 84 ? 25 : 15, maxPoints: 25),
      SafetyScoreBreakdownItem(label: const Bi("Link & message safety", "أمان الروابط والرسائل"), points: score >= 58 ? 25 : 8, maxPoints: 25),
      SafetyScoreBreakdownItem(label: const Bi("WhatsApp account security", "أمان حساب واتساب"), points: score >= 58 ? 25 : 10, maxPoints: 25),
      SafetyScoreBreakdownItem(label: const Bi("App permission hygiene", "نظافة صلاحيات التطبيقات"), points: score >= 84 ? 21 : 8, maxPoints: 25),
    ];
  }
}

/// Single place every screen gets its repositories from.
///
/// `FlavorConfig.usesMockData` (true ONLY for the `demo` flavor) is the ONLY
/// switch here — see lib/config/flavor.dart and the enforcing
/// test/flavor_test.dart. Staging/production must never construct a
/// `Mock*Repository`, per the real-Android-MVP milestone's explicit
/// requirement that "no mock service is used in the staging build".
///
/// `whatsApp`/`notifications`/`safetyScore` do NOT yet have a Real
/// implementation — they are not among the ten Workstreams of this
/// milestone (see docs/product/sprint-log.md's real-Android-MVP entry).
/// Rather than silently serving mock data as if it were real in a
/// staging/production build, accessing them in a non-demo flavor throws
/// immediately and loudly. This is intentional: a visible crash during
/// development is far preferable to shipping simulated WhatsApp/notification/
/// safety-score data disguised as a real result.
class RepositoryProvider {
  RepositoryProvider._();

  static final CleanRepository clean =
      FlavorConfig.usesMockData ? MockCleanRepository() : RealCleanRepository();
  static final ProtectRepository protect =
      FlavorConfig.usesMockData ? MockProtectRepository() : RealProtectRepository();

  static WhatsAppRepository get whatsApp {
    if (FlavorConfig.usesMockData) return MockWhatsAppRepository();
    throw UnimplementedError(
      "WhatsApp Security Center has no Real* implementation yet — it is out of "
      "scope for the current real-Android-MVP milestone (see the ten Workstreams "
      "in docs/product/sprint-log.md). Refusing to serve mock data in the "
      "${FlavorConfig.label} flavor instead of silently faking a real result.",
    );
  }

  static NotificationsRepository get notifications {
    if (FlavorConfig.usesMockData) return MockNotificationsRepository();
    throw UnimplementedError(
      "Notifications has no Real* implementation yet — out of scope for the "
      "current real-Android-MVP milestone. Refusing to serve mock data in the "
      "${FlavorConfig.label} flavor.",
    );
  }

  static SafetyScoreRepository get safetyScore {
    if (FlavorConfig.usesMockData) return MockSafetyScoreRepository();
    throw UnimplementedError(
      "Safety Score has no Real* implementation yet — out of scope for the "
      "current real-Android-MVP milestone. Refusing to serve mock data in the "
      "${FlavorConfig.label} flavor.",
    );
  }
}
