import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUser = 'user_data';
  static const String keySelectedTenant = 'selected_tenant';

  static SharedPreferences? _prefs;

  // Stream broadcast untuk memberitahu AuthNotifier ketika sesi habis / unauthorized
  static final StreamController<void> _authExpiredController = StreamController<void>.broadcast();
  static Stream<void> get onAuthExpired => _authExpiredController.stream;

  static void notifyAuthExpired() {
    if (!_authExpiredController.isClosed) {
      _authExpiredController.add(null);
    }
  }

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await init();
    await _prefs?.setString(keyAccessToken, accessToken);
    await _prefs?.setString(keyRefreshToken, refreshToken);
  }

  static String? getAccessToken() {
    return _prefs?.getString(keyAccessToken);
  }

  /// Appends `?token=...` or `&token=...` to authenticated GET download/PDF URLs opened in browser tabs.
  static String appendAuthToken(String url) {
    final token = getAccessToken();
    if (token == null || token.isEmpty) return url;
    final sep = url.contains('?') ? '&' : '?';
    return '$url${sep}token=${Uri.encodeQueryComponent(token)}';
  }

  static String? getRefreshToken() {
    return _prefs?.getString(keyRefreshToken);
  }

  static Future<void> saveSelectedTenant({required String kode, required String nama}) async {
    await init();
    await _prefs?.setString('${keySelectedTenant}_code', kode);
    await _prefs?.setString('${keySelectedTenant}_name', nama);
  }

  static String? getSelectedTenantCode() {
    return _prefs?.getString('${keySelectedTenant}_code');
  }

  static String? getSelectedTenantName() {
    return _prefs?.getString('${keySelectedTenant}_name');
  }

  static Future<void> clearAuth() async {
    await init();
    await _prefs?.remove(keyAccessToken);
    await _prefs?.remove(keyRefreshToken);
    await _prefs?.remove(keyUser);
    notifyAuthExpired();
  }
}
