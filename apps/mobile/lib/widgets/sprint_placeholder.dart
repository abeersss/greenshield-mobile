import "package:flutter/material.dart";

/// A clearly-labeled placeholder for a screen/feature not yet implemented.
/// Per the project's development rules: "Do not create placeholder buttons
/// that do nothing without labelling them." Every unfinished screen uses
/// this widget instead of a silent stub, so it's always obvious to anyone
/// running the app — including the product owner — what is and isn't real
/// yet.
class SprintPlaceholder extends StatelessWidget {
  final String titleAr;
  final String titleEn;
  final String plannedSprint;

  const SprintPlaceholder({
    super.key,
    required this.titleAr,
    required this.titleEn,
    required this.plannedSprint,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.construction, size: 40, color: Colors.grey),
            const SizedBox(height: 12),
            Text(titleAr, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
            Text(titleEn, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              "قيد التطوير — $plannedSprint / Under development — $plannedSprint",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
