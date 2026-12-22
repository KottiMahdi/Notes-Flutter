import 'package:flutter_test/flutter_test.dart';
import 'package:notes_management_mobile_application/services/app_engagement_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppEngagementService', () {
    test('waits seven days from first use and offers rating only once',
        () async {
      SharedPreferences.setMockInitialValues({});
      final service = AppEngagementService();
      final firstUse = DateTime(2026, 1, 1);

      expect(await service.shouldPromptForRating(now: firstUse), isFalse);
      expect(
        await service.shouldPromptForRating(
          now: firstUse.add(const Duration(days: 6, hours: 23)),
        ),
        isFalse,
      );
      expect(
        await service.shouldPromptForRating(
          now: firstUse.add(AppEngagementService.ratingPromptDelay),
        ),
        isTrue,
      );
      expect(
        await service.shouldPromptForRating(
          now: firstUse.add(const Duration(days: 30)),
        ),
        isFalse,
      );
    });

    test('does not prompt if the device clock moves before first use',
        () async {
      SharedPreferences.setMockInitialValues({});
      final service = AppEngagementService();
      final firstUse = DateTime(2026, 1, 10);

      await service.shouldPromptForRating(now: firstUse);

      expect(
        await service.shouldPromptForRating(
          now: firstUse.subtract(const Duration(days: 1)),
        ),
        isFalse,
      );
    });
  });
}
