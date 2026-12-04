// mobile_app/lib/core/utils/universal_downloader_web.dart
import 'dart:async';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:flutter/foundation.dart';

Future<void> downloadUniversalFile(String url, {String? fileName}) async {
  final fullUrl = url.startsWith('http') ? url : '${html.window.location.origin}$url';
  final effectiveFileName = (fileName != null && fileName.isNotEmpty)
      ? fileName
      : (url.split('/').last.split('?').first.isNotEmpty
          ? url.split('/').last.split('?').first
          : 'download');

  debugPrint('[UniversalDownloader] Downloading: $fullUrl as $effectiveFileName');

  // Strategy 1: Synchronous AnchorElement dispatch (Maintains active User Activation in Chromium & Safari)
  try {
    final anchor = html.AnchorElement(href: fullUrl)
      ..setAttribute('download', effectiveFileName)
      ..download = effectiveFileName
      ..target = '_blank'
      ..style.display = 'none';
    html.document.body?.children.add(anchor);
    anchor.click();

    Timer(const Duration(seconds: 2), () {
      try {
        anchor.remove();
      } catch (_) {}
    });
    return;
  } catch (e) {
    debugPrint('[UniversalDownloader] Strategy 1 failed: $e, falling back to Blob XHR...');
  }

  // Strategy 2: Blob fetch via HttpRequest
  try {
    final req = await html.HttpRequest.request(
      fullUrl,
      responseType: 'blob',
    );
    if (req.status == 200 && req.response != null) {
      final blob = req.response as html.Blob;
      final blobUrl = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: blobUrl)
        ..setAttribute('download', effectiveFileName)
        ..download = effectiveFileName
        ..style.display = 'none';
      html.document.body?.children.add(anchor);
      anchor.click();

      Timer(const Duration(seconds: 4), () {
        try {
          anchor.remove();
          html.Url.revokeObjectUrl(blobUrl);
        } catch (_) {}
      });
      return;
    }
  } catch (e) {
    debugPrint('[UniversalDownloader] Strategy 2 failed: $e');
  }

  // Strategy 3: Direct window location navigation
  try {
    html.window.location.assign(fullUrl);
  } catch (e) {
    debugPrint('[UniversalDownloader] Strategy 3 failed: $e');
  }
}
