// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilllink/screens/splash/splash_screen.dart';
import 'package:skilllink/screens/welcome/welcome_screen.dart';

void main() {
  testWidgets('Splash screen navigates to welcome screen after delay', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/welcome': (context) => const WelcomeScreen(),
        },
        home: const SplashScreen(nextRoute: '/welcome'),
      ),
    );

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 3400));
    await tester.pump();

    expect(find.byType(WelcomeScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
