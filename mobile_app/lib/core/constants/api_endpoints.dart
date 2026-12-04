import 'package:flutter/foundation.dart';

class ApiEndpoints {
  // Docker Backend Port di host PC adalah 3001
  // Otomatis deteksi Flutter Web / Desktop (localhost) vs Android Emulator (10.0.2.2)
  static String get baseUrl {
    if (kIsWeb) {
      return '${Uri.base.origin}/api';
    }
    // Mobile Android APK & Desktop: gunakan domain online publik produksi
    return 'https://api.smkdw.id/api';
  }
  
  // Alternative local web / desktop base url
  static const String localWebBaseUrl = 'http://localhost:3001/api';

  // Auth
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String me = '/auth/me';

  // Super Admin
  static const String superAdminTenants = '/super-admin/tenants';

  // Admin Sekolah
  static const String adminUsers = '/admin-sekolah/users';

  // Absensi
  static const String absensiGps = '/absensi/gps';
  static const String absensiMapel = '/absensi/mapel';
  static const String rfidScan = '/rfid/scan';

  // Notifications
  static const String notifications = '/notifications';

  // E-Wallet
  static const String ewalletBalance = '/ewallet/balance';

  // Executive Leadership & SMS Dashboard
  static const String executiveDashboard = '/executive/dashboard';
  static const String executiveProgramKerja = '/executive/program-kerja';
}
