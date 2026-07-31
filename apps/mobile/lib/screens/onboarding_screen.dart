import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

class _OnboardingPage {
  final IconData icon;
  final Bi title;
  final Bi body;
  const _OnboardingPage({required this.icon, required this.title, required this.body});
}

const _pages = [
  _OnboardingPage(
    icon: Icons.cleaning_services,
    title: Bi("Free up space", "حرّر مساحة تخزين"),
    body: Bi(
      "Find duplicate photos, similar photos, duplicate contacts, and apps you no longer use.",
      "اعثر على الصور المكررة والمتشابهة وجهات الاتصال المكررة والتطبيقات التي لم تعد تستخدمها.",
    ),
  ),
  _OnboardingPage(
    icon: Icons.security,
    title: Bi("Check links before you tap", "تحقق من الروابط قبل الضغط عليها"),
    body: Bi(
      "Scan suspicious links, QR codes, SMS messages, emails, and shared files for warning signs.",
      "افحص الروابط المشبوهة ورموز QR والرسائل النصية والبريد الإلكتروني والملفات المشتركة بحثًا عن علامات تحذيرية.",
    ),
  ),
  _OnboardingPage(
    icon: Icons.chat,
    title: Bi("Keep WhatsApp under your control", "حافظ على واتساب تحت سيطرتك"),
    body: Bi(
      "Review linked devices, two-step verification, and backup encryption in one place.",
      "راجع الأجهزة المرتبطة والتحقق بخطوتين وتشفير النسخ الاحتياطي في مكان واحد.",
    ),
  ),
  _OnboardingPage(
    icon: Icons.science_outlined,
    title: Bi("This is a demo build", "هذا إصدار تجريبي"),
    body: Bi(
      "Every scan result you'll see is simulated sample data — nothing here comes from a real backend yet.",
      "كل نتيجة فحص سترها هي بيانات تجريبية محاكاة — لا شيء هنا يأتي من خادم حقيقي بعد.",
    ),
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  void _finish() {
    context.appState.markOnboardingSeen();
    Navigator.of(context).pushReplacementNamed("/permissions");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _finish,
                child: Text(context.t(const Bi("Skip", "تخطي"))),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final page = _pages[i];
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(page.icon, size: 72, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(height: 24),
                        Text(context.t(page.title), style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        Text(context.t(page.body), style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _index ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _index ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outline,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (_index == _pages.length - 1) {
                      _finish();
                    } else {
                      _controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
                    }
                  },
                  child: Text(_index == _pages.length - 1
                      ? context.t(const Bi("Get started", "ابدأ الآن"))
                      : context.t(const Bi("Next", "التالي"))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
