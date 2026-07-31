import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:greenshield_mobile/main.dart";

void main() {
  testWidgets("Root shell shows six-tab navigation (English/LTR default)", (WidgetTester tester) async {
    await tester.pumpWidget(const GreenShieldApp(initialRoute: "/home"));
    await tester.pumpAndSettle();

    // Six navigation destinations per the Information Architecture.
    expect(find.byType(NavigationDestination), findsNWidgets(6));

    final BuildContext context = tester.element(find.byType(NavigationBar));
    expect(Directionality.of(context), TextDirection.ltr);
  });

  testWidgets("Root shell mirrors to RTL when Arabic is selected", (WidgetTester tester) async {
    await tester.pumpWidget(const GreenShieldApp(initialRoute: "/home", initialLocale: Locale("ar")));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationDestination), findsNWidgets(6));

    final BuildContext context = tester.element(find.byType(NavigationBar));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets("Splash screen advances to language selection", (WidgetTester tester) async {
    await tester.pumpWidget(const GreenShieldApp());
    // Splash renders immediately with an indeterminate progress indicator.
    expect(find.text("GreenShield"), findsWidgets);

    // Let the splash timer fire and the app settle on Language Selection.
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text("Choose your language"), findsOneWidget);
  });

  testWidgets("Demo banner is visible on the Home tab", (WidgetTester tester) async {
    await tester.pumpWidget(const GreenShieldApp(initialRoute: "/home"));
    await tester.pumpAndSettle();

    expect(find.text("Demo Mode – Results are simulated"), findsOneWidget);
  });
}
