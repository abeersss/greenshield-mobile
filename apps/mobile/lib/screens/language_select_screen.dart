import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

class LanguageSelectScreen extends StatelessWidget {
  const LanguageSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 84,
                height: 84,
                child: Image.asset(
                  "assets/branding/greenshield_logo.png",
                  fit: BoxFit.contain,
                  semanticLabel: "GreenShield logo",
                ),
              ),
              const SizedBox(height: 16),
              Text(
                context.t(const Bi("Choose your language", "اختر لغتك")),
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              _LanguageCard(
                label: "English",
                subtitle: "Left-to-right",
                onTap: () {
                  context.appState.setLocale(const Locale("en"));
                  Navigator.of(context).pushReplacementNamed("/onboarding");
                },
              ),
              const SizedBox(height: 16),
              _LanguageCard(
                label: "العربية",
                subtitle: "من اليمين إلى اليسار",
                onTap: () {
                  context.appState.setLocale(const Locale("ar"));
                  Navigator.of(context).pushReplacementNamed("/onboarding");
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  const _LanguageCard({required this.label, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.titleMedium),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
