import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/school_config.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/storage_service.dart';
import '../models/user_model.dart';
import '../models/tenant_model.dart';

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final UserModel? user;
  final TenantModel? selectedTenant;
  final String? errorMessage;

  AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.user,
    this.selectedTenant,
    this.errorMessage,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    UserModel? user,
    TenantModel? selectedTenant,
    String? errorMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      selectedTenant: selectedTenant ?? this.selectedTenant,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final sub = StorageService.onAuthExpired.listen((_) {
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        user: null,
      );
    });
    ref.onDispose(() => sub.cancel());

    Future.microtask(() => checkInitialAuth());
    return AuthState();
  }

  Future<void> checkInitialAuth() async {
    state = state.copyWith(isLoading: true);
    try {
      final token = StorageService.getAccessToken();
      final savedTenantCode = StorageService.getSelectedTenantCode();
      final savedTenantName = StorageService.getSelectedTenantName();

      TenantModel? tenant;
      if (savedTenantCode != null && savedTenantName != null) {
        tenant = TenantModel(
          id: '',
          kode: savedTenantCode,
          nama: savedTenantName,
        );
      }

      if (token == null || token.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          selectedTenant: tenant,
        );
        return;
      }

      // Fetch user profile from API /auth/me
      final response = await ApiClient.dio.get(ApiEndpoints.me);
      if (response.statusCode == 200 && response.data['success'] == true) {
        final userData = UserModel.fromJson(response.data['data']);
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: userData,
          selectedTenant: userData.tenant ?? tenant,
        );
      } else {
        await StorageService.clearAuth();
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          selectedTenant: tenant,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void selectTenant(TenantModel tenant) {
    StorageService.saveSelectedTenant(kode: tenant.kode, nama: tenant.nama);
    state = state.copyWith(selectedTenant: tenant);
  }

  void clearSelectedTenant() {
    state = AuthState(
      isLoading: false,
      isAuthenticated: false,
      user: null,
      selectedTenant: null,
    );
  }

  Future<bool> login({
    required String username,
    required String password,
    String? tenantKode,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final cleanUsername = username.trim();

    // Tentukan kode sekolah tenant otomatis:
    String? effectiveTenantKode = tenantKode ?? state.selectedTenant?.kode;
    if (effectiveTenantKode == null || effectiveTenantKode.isEmpty) {
      if (cleanUsername.endsWith('.dw')) {
        effectiveTenantKode = 'SMK-DW-KROMENGAN';
      } else if (cleanUsername.endsWith('.sas')) {
        effectiveTenantKode = 'SMK-SAS-1';
      } else if (!cleanUsername.startsWith('super') && SchoolConfig.tenantId.isNotEmpty) {
        effectiveTenantKode = SchoolConfig.tenantId;
      }
    }

    try {
      final Map<String, dynamic> payload = {
        'username': cleanUsername,
        'password': password,
      };
      if (effectiveTenantKode != null && effectiveTenantKode.isNotEmpty) {
        payload['tenantKode'] = effectiveTenantKode.trim();
      }

      Response response;
      try {
        response = await ApiClient.dio.post(
          ApiEndpoints.login,
          data: payload,
        );
      } on DioException {
        // Jika gagal dan menyertakan tenantKode, coba sekali lagi tanpa tenantKode (auto-detect global di backend)
        if (effectiveTenantKode != null) {
          try {
            response = await ApiClient.dio.post(
              ApiEndpoints.login,
              data: {
                'username': cleanUsername,
                'password': password,
              },
            );
          } catch (_) {
            rethrow;
          }
        } else {
          rethrow;
        }
      }

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final accessToken = data['accessToken'] as String;
        final refreshToken = data['refreshToken'] as String;
        final user = UserModel.fromJson(data['user']);

        await StorageService.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );

        if (user.tenant != null) {
          await StorageService.saveSelectedTenant(
            kode: user.tenant!.kode,
            nama: user.tenant!.nama,
          );
        }

        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: user,
          selectedTenant: user.tenant ?? state.selectedTenant,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: response.data['message'] ?? 'Login gagal',
        );
        return false;
      }
    } on DioException catch (dioErr) {
      String serverMsg;
      if (dioErr.response?.data is Map && dioErr.response?.data['message'] != null) {
        serverMsg = dioErr.response!.data['message'].toString();
      } else if (dioErr.response?.statusCode == 502) {
        serverMsg = 'Server backend belum aktif atau sedang dalam pemeliharaan (502 Bad Gateway).';
      } else if (dioErr.response?.statusCode == 503) {
        serverMsg = 'Server sedang sibuk atau tidak tersedia (503 Service Unavailable).';
      } else if (dioErr.response?.statusCode == 500) {
        serverMsg = 'Terjadi kesalahan internal pada server (500 Internal Server Error).';
      } else if (dioErr.type == DioExceptionType.connectionTimeout || dioErr.type == DioExceptionType.receiveTimeout) {
        serverMsg = 'Waktu koneksi ke server habis (Timeout). Periksa koneksi internet Anda.';
      } else if (dioErr.type == DioExceptionType.connectionError) {
        serverMsg = 'Tidak dapat menghubungi server. Periksa koneksi internet atau pengaturan server.';
      } else {
        serverMsg = dioErr.message ?? 'Terjadi kendala pada jaringan server.';
      }

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Koneksi Server: $serverMsg',
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> loginAsRole(String role, {String? customName}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final tenant = state.selectedTenant ??
        TenantModel(
          id: 'tenant-smk-sas-1',
          kode: 'SMK-SAS-1',
          nama: 'SMK SAS 1 Jakarta',
        );

    final user = UserModel(
      id: 'demo-${role.toLowerCase()}',
      username: '${role.toLowerCase().replaceAll('_', '')}.sas',
      nama: customName ?? _getDefaultNameForRole(role),
      email: '${role.toLowerCase()}@smksas1.sch.id',
      role: role,
      tenant: tenant,
    );

    await StorageService.saveTokens(
      accessToken: 'demo_token_${role.toLowerCase()}',
      refreshToken: 'demo_refresh_${role.toLowerCase()}',
    );
    await StorageService.saveSelectedTenant(
      kode: tenant.kode,
      nama: tenant.nama,
    );

    state = state.copyWith(
      isLoading: false,
      isAuthenticated: true,
      user: user,
      selectedTenant: tenant,
    );
    return true;
  }

  String _getDefaultNameForRole(String role) {
    switch (role) {
      case 'SUPER_ADMIN':
        return 'Super Administrator SAS';
      case 'ADMIN_SEKOLAH':
        return 'Admin Sekolah SAS';
      case 'KEPALA_SEKOLAH':
        return 'Drs. H. Ahmad Dahlan, M.Pd.';
      case 'WAKA_KURIKULUM':
        return 'Budi Santoso, S.Pd., M.Kom.';
      case 'WAKA_KESISWAAN':
        return 'Rahmat Hidayat, S.Pd.';
      case 'WAKA_SARPRAS':
        return 'Hendra Gunawan, S.T.';
      case 'WAKA_HUMAS':
        return 'Siti Nurhaliza, S.Pd.';
      case 'KTU':
        return 'Dra. Endang Sulastri';
      case 'STAF_TU':
        return 'Maya Indah, A.Md.';
      case 'BENDAHARA':
        return 'Ratna Dewi, S.E., M.M.';
      case 'OPERATOR':
        return 'Fajar Nugraha, S.Kom.';
      case 'KAPROG_TSM':
        return 'Wahyu Hidayat, S.T.';
      case 'KAPROG_TKJ':
        return 'Rian Pratama, M.Kom.';
      case 'GURU':
        return 'Budi Santoso, S.Pd.';
      case 'WALI_KELAS':
        return 'Agus Setiawan, S.Pd.';
      case 'KOORDINATOR_BK':
        return 'Dra. Hj. Sri Wahyuni, M.Psi.';
      case 'GURU_BK':
        return 'Dewi Kartika, S.Psi., M.Pd.';
      case 'KEPALA_BENGKEL':
        return 'Ir. Joko Susilo';
      case 'KEPALA_LAB_IPAS':
        return 'Nurul Hidayati, S.Si.';
      case 'KEPALA_LAB_KOMPUTER':
        return 'Rian Pratama, M.Kom.';
      case 'TEKNISI_LABORAN':
        return 'Dedi Kurniawan, A.Md.T.';
      case 'KEPALA_PERPUSTAKAAN':
        return 'Sri Rahayu, S.I.Pust.';
      case 'PETUGAS_PERPUSTAKAAN':
        return 'Anita Larasati, S.Hum.';
      case 'SATPAM':
        return 'Bambang Supriyanto';
      case 'PETUGAS_UKS':
        return 'Ns. Fitri Handayani, S.Kep.';
      case 'PETUGAS_KANTIN':
        return 'Ibu Hj. Aminah';
      case 'PETUGAS_MARKETPLACE':
        return 'Dina Marlina, S.E.';
      case 'SOPIR':
        return 'Pak Joko Susilo (Sopir)';
      case 'PETUGAS_KEBERSIHAN':
        return 'Pak Sutrisno';
      case 'ORANG_TUA':
        return 'Bpk. Hendra Pratama (Wali Siswa)';
      case 'SISWA':
        return 'Muhammad Rizky Pratama';
      case 'ALUMNI':
        return 'Rian Hidayat, A.Md.';
      default:
        return 'Pengguna $role';
    }
  }

  Future<bool> updateAvatar(String newAvatarUrl) async {
    if (state.user == null) return false;

    final updatedUser = state.user!.copyWith(avatar: newAvatarUrl);
    state = state.copyWith(user: updatedUser);

    try {
      final response = await ApiClient.dio.put(
        ApiEndpoints.me,
        data: {'avatar': newAvatarUrl},
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return true;
      }
    } catch (_) {
      // Local state is already updated
    }
    return true;
  }

  Future<void> logout() async {
    await StorageService.clearAuth();
    state = AuthState(
      isLoading: false,
      isAuthenticated: false,
      user: null,
      selectedTenant: state.selectedTenant,
    );
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
