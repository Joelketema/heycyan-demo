// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:heycyan_companion/main.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heycyan_companion/features/splash/presentation/splash_screen.dart';

void main() {
  testWidgets('HeyCyan companion app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: HeyCyanCompanionApp(),
      ),
    );

    // Verify that the splash screen or initial elements are loaded.
    expect(find.byType(SplashScreen), findsOneWidget);

    // Let the splash screen auto-transition timer complete so no timers are left pending.
    await tester.pump(const Duration(seconds: 3));
  });
}
