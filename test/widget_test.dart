import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pin_compas/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Landing page shows title and add pin', (WidgetTester tester) async {
    await tester.pumpWidget(const PinCompasApp());
    await tester.pump();

    expect(find.text('Pin Compas'), findsOneWidget);
    expect(find.text('powered by bai & cursor'), findsOneWidget);
    expect(find.text('Add pin'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
