import 'package:flutter_test/flutter_test.dart';

import 'package:agrocare_ethiopia/main.dart';
import 'package:agrocare_ethiopia/screens/welcome_screen.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('App starts and shows the welcome screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const AgroCareApp(
        initialLocale: Locale('en'),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
  });
}