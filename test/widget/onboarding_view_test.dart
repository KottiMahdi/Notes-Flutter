import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_management_mobile_application/views/onboarding/onboarding_view.dart';

void main() {
  testWidgets('skip completes onboarding from the first page', (tester) async {
    var completed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingView(
          onComplete: () async {
            completed = true;
          },
        ),
      ),
    );

    expect(find.text('Organize every idea'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pump();

    expect(completed, isTrue);
  });

  testWidgets('next pages lead to get started and complete onboarding',
      (tester) async {
    var completed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingView(
          onComplete: () async {
            completed = true;
          },
        ),
      ),
    );

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Write notes your way'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Pick up where you left off'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pump();

    expect(completed, isTrue);
  });
}
