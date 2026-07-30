import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:greenshield_mobile/main.dart";

void main() {
  testWidgets("App shows six-tab navigation and defaults to Arabic locale", (WidgetTester tester) async {
    await tester.pumpWidget(const GreenShieldApp());
    await tester.pumpAndSettle();

    // Six navigation destinations per the Information Architecture.
    expect(find.byType(NavigationDestination), findsNWidgets(6));

    // Arabic-first: the app's root Directionality should be RTL by default.
    final BuildContext context = tester.element(find.byType(NavigationBar));
    expect(Directionality.of(context), TextDirection.rtl);
  });
}
