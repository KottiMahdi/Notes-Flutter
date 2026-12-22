import 'package:shared_preferences/shared_preferences.dart';

import '../core/error/app_logger.dart';
import '../core/error/failures.dart';

class OnboardingPreferencesService {
  static const _completedKey = 'onboarding_completed';

  Future<bool> hasCompletedOnboarding() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getBool(_completedKey) == true;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not load onboarding status',
        error: error,
        stackTrace: stackTrace,
        name: 'cache',
      );
      return false;
    }
  }

  Future<void> completeOnboarding() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_completedKey, true);
    } catch (error, stackTrace) {
      throw CacheFailure(cause: error, stackTrace: stackTrace);
    }
  }
}
