import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Konfigurasi Identitas Sekolah untuk White-Labeling SaaS
/// Setiap sekolah yang dibundel APK-nya memiliki identitas unik:
/// Nama Sekolah, Logo, NPSN, Slogan, dan Warna Khas.
class SchoolConfig {
  static String appName = 'DW REV.4.0';
  static String tenantId = 'SMK-DW-KROMENGAN';
  static String schoolName = 'SMK DHARMA WANITA KROMENGAN';
  static String schoolShortName = 'SMK DW Kromengan';
  static String tagline = 'Unggul, Berkarakter & Terpercaya';
  static String npsn = '20517748';
  static String address = 'Kromengan, Kab. Malang, Jawa Timur';
  static String logoAsset = 'assets/icons/icon.png';
  static String heroBadge = 'SMK Bisa! SMK Hebat!';
  static Color primaryColor = const Color(0xFF1E3A8A);
  static Color accentColor = const Color(0xFF2563EB);
  static String apiBaseUrl = 'https://api.smkdw.id/api';

  static bool _isLoaded = false;

  /// Membaca konfigurasi dari assets/config/school_config.json saat aplikasi pertama kali berjalan
  static Future<void> load() async {
    if (_isLoaded) return;
    try {
      final jsonString = await rootBundle.loadString('assets/config/school_config.json');
      final Map<String, dynamic> data = json.decode(jsonString);

      appName = data['app_name'] ?? appName;
      tenantId = data['tenant_id'] ?? tenantId;
      schoolName = data['school_name'] ?? schoolName;
      schoolShortName = data['school_short_name'] ?? schoolShortName;
      tagline = data['tagline'] ?? tagline;
      npsn = data['npsn'] ?? npsn;
      address = data['address'] ?? address;
      logoAsset = data['logo_asset'] ?? logoAsset;
      heroBadge = data['hero_badge'] ?? heroBadge;
      apiBaseUrl = data['api_base_url'] ?? apiBaseUrl;

      if (data['primary_color'] != null) {
        primaryColor = _hexToColor(data['primary_color']);
      }
      if (data['accent_color'] != null) {
        accentColor = _hexToColor(data['accent_color']);
      }
      _isLoaded = true;
    } catch (e) {
      debugPrint('Menggunakan konfigurasi default: $e');
      _isLoaded = true;
    }
  }

  static Color _hexToColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) buffer.write('ff');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}
