import 'package:shared_preferences/shared_preferences.dart';

import '../core/error/failures.dart';

class AppEngagementService {
  static const _firstUseAtKey = 'app_first_use_at';
  static const _ratingPromptShownKey = 'rating_prompt_shown';
  static const ratingPromptDelay = Duration(days: 7);

  Future<bool> shouldPromptForRating({DateTime? now}) async {
    final currentTime = now ?? DateTime.now();
    try {
      final preferences = await SharedPreferences.getInstance();
      if (preferences.getBool(_ratingPromptShownKey) == true) {
        return false;
      }

      final firstUseAtMillis = preferences.getInt(_firstUseAtKey);
      if (firstUseAtMillis == null) {
        final saved = await preferences.setInt(
          _firstUseAtKey,
          currentTime.millisecondsSinceEpoch,
        );
        if (!saved) {
          throw StateError('Could not save the first app use time.');
        }
        return false;
      }

      final firstUseAt = DateTime.fromMillisecondsSinceEpoch(firstUseAtMillis);
      if (currentTime.isBefore(firstUseAt.add(ratingPromptDelay))) {
        return false;
      }

      final saved = await preferences.setBool(_ratingPromptShownKey, true);
      if (!saved) {
        throw StateError('Could not save the rating prompt status.');
      }
      return true;
    } catch (error, stackTrace) {
      if (error is Failure) rethrow;
      throw CacheFailure(cause: error, stackTrace: stackTrace);
    }
  }
}
