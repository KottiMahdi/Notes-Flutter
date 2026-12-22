import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AppPromotionService {
  static final Uri playStoreUri = Uri.parse(
    'https://play.google.com/store/apps/details?id=com.blockNote.app',
  );

  Future<void> rateApp() async {
    final opened = await launchUrl(
      playStoreUri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened) {
      throw StateError('The Play Store could not be opened.');
    }
  }

  Future<void> shareApp() async {
    await SharePlus.instance.share(
      ShareParams(
        text: 'Try NoteNest for organizing your notes: $playStoreUri',
      ),
    );
  }
}
