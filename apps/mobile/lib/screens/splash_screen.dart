import "dart:async";
import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1400), _advance);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _advance() {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed("/language-select");
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.primary,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 132,
                height: 132,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: Image.asset(
                  "assets/branding/greenshield_logo.png",
                  fit: BoxFit.contain,
                  semanticLabel: "GreenShield logo",
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "GreenShield",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                context.t(const Bi(
                  "Clean Your Phone. Protect Your Digital Life.",
                  "نظّف هاتفك واحمِ حياتك الرقمية",
                )),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onPrimary.withValues(alpha: 0.9)),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 3, color: scheme.onPrimary),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  _timer?.cancel();
                  _advance();
                },
                child: Text(
                  context.t(const Bi("Tap to continue", "اضغط للمتابعة")),
                  style: TextStyle(color: scheme.onPrimary.withValues(alpha: 0.85)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
