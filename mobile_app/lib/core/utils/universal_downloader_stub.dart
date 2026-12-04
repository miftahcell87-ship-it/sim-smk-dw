// mobile_app/lib/core/utils/universal_downloader_stub.dart
import 'package:url_launcher/url_launcher.dart';

Future<void> downloadUniversalFile(String url, {String? fileName}) async {
  try {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  } catch (e) {
    // Fallback
    try {
      await launchUrl(Uri.parse(url));
    } catch (_) {}
  }
}

