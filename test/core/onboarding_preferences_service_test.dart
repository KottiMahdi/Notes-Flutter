import 'package:flutter_test/flutter_test.dart';
import 'package:notes_management_mobile_application/services/onboarding_preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('onboarding status persists after completion', () async {
    SharedPreferences.setMockInitialValues({});
    final service = OnboardingPreferencesService();

    expect(await service.hasCompletedOnboarding(), isFalse);

    await service.completeOnboarding();

    expect(await service.hasCompletedOnboarding(), isTrue);
  });
}
