import 'package:flutter_test/flutter_test.dart';

import 'package:agrocare_ethiopia/main.dart';
import 'package:agrocare_ethiopia/screens/home_screen.dart';

void main() {
  testWidgets('App starts and shows the home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AgroCareApp());

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
