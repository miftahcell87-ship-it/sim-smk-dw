import 'dart:async';
import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../storage/storage_service.dart';

class AuthInterceptor extends Interceptor {
  // Mutex untuk mencegah Race Condition / Thundering Herd saat banyak request 401 bersamaan
  static Completer<String?>? _refreshCompleter;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = StorageService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    // Attach selected school tenant header if available
    final tenantCode = StorageService.getSelectedTenantCode();
    if (tenantCode != null && tenantCode.isNotEmpty) {
      options.headers['X-Tenant-Code'] = tenantCode;
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Jika request adalah ke endpoint login atau refresh itu sendiri, jangan coba refresh lagi
      final requestPath = err.requestOptions.path;
      if (requestPath.contains('/auth/login') || requestPath.contains('/auth/refresh')) {
        return handler.next(err);
      }

      final refreshToken = StorageService.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        String? newAccessToken;

        // 1. Jika sudah ada proses refresh yang sedang berjalan di background, tunggu proses tersebut
        if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
          try {
            newAccessToken = await _refreshCompleter!.future;
          } catch (_) {
            newAccessToken = null;
          }
        } else {
          // 2. Jika belum ada, mulai proses refresh tunggal
          _refreshCompleter = Completer<String?>();
          try {
            final refreshDio = Dio(BaseOptions(
              baseUrl: ApiEndpoints.baseUrl,
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
            ));
            final res = await refreshDio.post('/auth/refresh', data: {
              'refreshToken': refreshToken,
            });

            if (res.statusCode == 200 && res.data != null && res.data['data'] != null) {
              final acc = res.data['data']['accessToken'] as String;
              final ref = res.data['data']['refreshToken'] as String;

              await StorageService.saveTokens(
                accessToken: acc,
                refreshToken: ref,
              );

              newAccessToken = acc;
              _refreshCompleter?.complete(acc);
            } else {
              _refreshCompleter?.complete(null);
            }
          } catch (e) {
            _refreshCompleter?.complete(null);
            await StorageService.clearAuth();
          } finally {
            _refreshCompleter = null;
          }
        }

        // 3. Jika berhasil mendapatkan access token baru, ulangi request yang sempat gagal
        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          try {
            final requestOptions = err.requestOptions;
            requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';

            final retryDio = Dio();
            final retryResponse = await retryDio.fetch(requestOptions);
            return handler.resolve(retryResponse);
          } catch (retryErr) {
            if (retryErr is DioException) {
              return handler.next(retryErr);
            }
          }
        }
      } else {
        await StorageService.clearAuth();
      }
    }
    return handler.next(err);
  }
}
