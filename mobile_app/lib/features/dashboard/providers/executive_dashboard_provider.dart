import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/executive_dashboard_model.dart';

final executiveDashboardProvider =
    AsyncNotifierProvider<ExecutiveDashboardNotifier, ExecutiveDashboardModel>(
  ExecutiveDashboardNotifier.new,
);

class ExecutiveDashboardNotifier extends AsyncNotifier<ExecutiveDashboardModel> {
  @override
  Future<ExecutiveDashboardModel> build() async {
    return _fetchData();
  }

  Future<ExecutiveDashboardModel> _fetchData() async {
    final dio = ref.read(apiClientProvider);
    try {
      final response = await dio.get(ApiEndpoints.executiveDashboard);
      if (response.statusCode == 200 && response.data != null) {
        final body = response.data;
        if (body is Map<String, dynamic> && body['data'] != null) {
          return ExecutiveDashboardModel.fromJson(body['data']);
        }
      }
      return ExecutiveDashboardModel.fallback();
    } on DioException {
      // Graceful offline fallback
      return ExecutiveDashboardModel.fallback();
    } catch (_) {
      return ExecutiveDashboardModel.fallback();
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchData());
  }

  // Fetch full list of programs for specific Waka
  Future<List<ProgramKerjaDetailItem>> fetchProgramKerjaList({
    required String bidang,
    String? status,
    String? search,
  }) async {
    final dio = ref.read(apiClientProvider);
    try {
      final response = await dio.get(
        ApiEndpoints.executiveProgramKerja,
        queryParameters: {
          'bidang': bidang,
          if (status != null && status != 'SEMUA') 'status': status,
          if (search != null && search.trim().isNotEmpty) 'search': search,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final body = response.data;
        if (body['data'] != null && body['data']['programs'] is List) {
          final list = body['data']['programs'] as List;
          return list.map((e) => ProgramKerjaDetailItem.fromJson(e)).toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  // Update status and RTL/evaluation of a program
  Future<bool> updateProgramStatus({
    required String id,
    required String status,
    String? hasil,
    String? kendala,
    String? evaluasi,
    String? tindakLanjut,
  }) async {
    final dio = ref.read(apiClientProvider);
    try {
      final response = await dio.patch(
        ApiEndpoints.executiveProgramKerja,
        data: {
          'id': id,
          'status': status,
          'hasil': ?hasil,
          'kendala': ?kendala,
          'evaluasi': ?evaluasi,
          'tindakLanjut': ?tindakLanjut,
        },
      );

      if (response.statusCode == 200) {
        // Automatically refresh main executive dashboard metrics!
        await refresh();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // Add new Program Kerja
  Future<bool> createProgramKerja(Map<String, dynamic> payload) async {
    final dio = ref.read(apiClientProvider);
    try {
      final response = await dio.post(
        ApiEndpoints.executiveProgramKerja,
        data: payload,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await refresh();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // Delete a Program Kerja
  Future<bool> deleteProgramKerja(String id) async {
    final dio = ref.read(apiClientProvider);
    try {
      final response = await dio.delete(
        ApiEndpoints.executiveProgramKerja,
        queryParameters: {'id': id},
      );

      if (response.statusCode == 200) {
        await refresh();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}

