import 'package:url_launcher/url_launcher.dart';

class UrlLauncherHelper {
  UrlLauncherHelper._();

  static Future<bool> launchWebSearch(String query) async {
    final String trimmed = query.trim();
    if (trimmed.isEmpty) return false;

    final Uri uri = Uri.https('www.google.com', '/search', {'q': trimmed});
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
