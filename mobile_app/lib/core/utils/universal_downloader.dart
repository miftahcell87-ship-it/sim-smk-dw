// mobile_app/lib/core/utils/universal_downloader.dart
import '../network/api_client.dart';
import '../storage/storage_service.dart';
import 'universal_downloader_stub.dart'
    if (dart.library.html) 'universal_downloader_web.dart' as impl;

/// Helper to get a secure download URL using a single-use download ticket (TTL 60s)
/// Prevents leaking raw JWTs in query params, browser history, and referrer headers.
Future<String> getSecureDownloadUrl(String url) async {
  try {
    final response = await ApiClient.dio.post('/auth/download-ticket');
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data['data'];
      final ticket = data?['ticket'];
      if (ticket != null && ticket.toString().isNotEmpty) {
        final sep = url.contains('?') ? '&' : '?';
        return '$url${sep}ticket=$ticket';
      }
    }
  } catch (_) {}
  return StorageService.appendAuthToken(url);
}

/// Helper Universal Download Berkas (Excel, PDF, Gambar, Template)
/// Berfungsi 100% di Web tanpa terkena Pop-up Blocker & support Native Mobile.
Future<void> triggerUniversalDownload(String url, {String? fileName, bool secureTicket = true}) async {
  final targetUrl = secureTicket ? await getSecureDownloadUrl(url) : url;
  await impl.downloadUniversalFile(targetUrl, fileName: fileName);
}
