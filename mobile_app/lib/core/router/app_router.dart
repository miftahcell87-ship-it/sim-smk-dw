import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/school_select_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/dashboard/screens/dashboard_shell.dart';
import '../../features/absensi/screens/absen_gps_screen.dart';
import '../../features/absensi/screens/absen_mapel_screen.dart';
import '../../features/absensi/screens/rekap_absensi_screen.dart';
import '../../features/rfid/screens/rfid_scanner_screen.dart';
import '../../features/akademik/screens/lms_screen.dart';
import '../../features/akademik/screens/cbt_exam_screen.dart';
import '../../features/akademik/screens/rapor_screen.dart';
import '../../features/surat/screens/cetak_surat_screen.dart';
import '../../features/dapodik/screens/dapodik_sync_screen.dart';
import '../../features/keuangan/screens/keuangan_screen.dart';
import '../../features/ktu/screens/ktu_screen.dart';
import '../../features/ewallet/screens/ewallet_screen.dart';
import '../../features/chat/screens/chat_screen.dart';
import '../../features/bk/screens/bk_screen.dart';
import '../../features/bengkel/screens/bengkel_screen.dart';
import '../../features/perpus/screens/perpus_screen.dart';
import '../../features/prakerin/screens/prakerin_screen.dart';
import '../../features/marketplace/screens/marketplace_screen.dart';
import '../../features/satpam/screens/satpam_screen.dart';
import '../../features/uks/screens/uks_screen.dart';
import '../../features/helpdesk/screens/helpdesk_screen.dart';
import '../../features/transportasi/screens/transportasi_screen.dart';
import '../../features/alumni/screens/alumni_screen.dart';
import '../../features/kantin/screens/kantin_screen.dart';
import '../../features/lab/screens/lab_screen.dart';
import '../../features/lab/screens/lab_komputer_screen.dart';
import '../../features/lab/screens/lab_ipas_screen.dart';
import '../../features/wali_kelas/screens/wali_kelas_screen.dart';
import '../../features/master/screens/master_data_screen.dart';
import '../../features/master/screens/tugas_tambahan_screen.dart';
import '../../features/settings/screens/server_config_screen.dart';
import '../../features/settings/screens/whatsapp_gateway_screen.dart';
import '../../features/settings/screens/hardware_hub_screen.dart';
import '../../features/settings/screens/backup_restore_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/map/screens/campus_map_screen.dart';
import '../../features/ppdb/screens/ppdb_screen.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<AuthState>(authProvider, (_, _) {
    refreshNotifier.refresh();
  });
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: refreshNotifier,
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/select-school',
        builder: (context, state) => const SchoolSelectScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardShell(),
      ),
      GoRoute(
        path: '/absen-gps',
        builder: (context, state) => const AbsenGpsScreen(),
      ),
      GoRoute(
        path: '/absen-mapel',
        builder: (context, state) => const AbsenMapelScreen(),
      ),
      GoRoute(
        path: '/rfid-scan',
        builder: (context, state) => const RfidScannerScreen(),
      ),
      GoRoute(
        path: '/rekap-absensi',
        builder: (context, state) => const RekapAbsensiScreen(),
      ),
      GoRoute(
        path: '/lms',
        builder: (context, state) => const LmsScreen(),
      ),
      GoRoute(
        path: '/cbt-exam',
        builder: (context, state) => const CbtExamScreen(),
      ),
      GoRoute(
        path: '/tugas-kbm',
        builder: (context, state) => const CbtExamScreen(),
      ),
      GoRoute(
        path: '/tugas-siswa',
        builder: (context, state) => const CbtExamScreen(),
      ),
      GoRoute(
        path: '/rapor',
        builder: (context, state) => const RaporScreen(),
      ),
      GoRoute(
        path: '/cetak-surat',
        builder: (context, state) => const CetakSuratScreen(),
      ),
      GoRoute(
        path: '/dapodik-sync',
        builder: (context, state) => const DapodikSyncScreen(),
      ),
      GoRoute(
        path: '/keuangan',
        builder: (context, state) => const KeuanganScreen(),
      ),
      GoRoute(
        path: '/ktu',
        builder: (context, state) => const KtuScreen(),
      ),
      GoRoute(
        path: '/ewallet',
        builder: (context, state) => const EwalletScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        path: '/bk',
        builder: (context, state) => const BkScreen(),
      ),
      GoRoute(
        path: '/bengkel',
        builder: (context, state) => const BengkelScreen(),
      ),
      GoRoute(
        path: '/perpus',
        builder: (context, state) => const PerpusScreen(),
      ),
      GoRoute(
        path: '/prakerin',
        builder: (context, state) => const PrakerinScreen(),
      ),
      GoRoute(
        path: '/marketplace',
        builder: (context, state) => const MarketplaceScreen(),
      ),
      GoRoute(
        path: '/satpam',
        builder: (context, state) => const SatpamScreen(),
      ),
      GoRoute(
        path: '/uks',
        builder: (context, state) => const UksScreen(),
      ),
      GoRoute(
        path: '/helpdesk',
        builder: (context, state) => const HelpdeskScreen(),
      ),
      GoRoute(
        path: '/transportasi',
        builder: (context, state) => const TransportasiScreen(),
      ),
      GoRoute(
        path: '/alumni',
        builder: (context, state) => const AlumniScreen(),
      ),
      GoRoute(
        path: '/kantin',
        builder: (context, state) => const KantinScreen(),
      ),
      GoRoute(
        path: '/lab',
        builder: (context, state) => const LabScreen(),
      ),
      GoRoute(
        path: '/lab-komputer',
        builder: (context, state) => const LabKomputerScreen(),
      ),
      GoRoute(
        path: '/lab-ipas',
        builder: (context, state) => const LabIpasScreen(),
      ),
      GoRoute(
        path: '/wali-kelas',
        builder: (context, state) => const WaliKelasScreen(),
      ),
      GoRoute(
        path: '/master-data',
        builder: (context, state) => const MasterDataScreen(),
      ),
      GoRoute(
        path: '/tugas-tambahan',
        builder: (context, state) => const TugasTambahanScreen(),
      ),
      GoRoute(
        path: '/server-config',
        builder: (context, state) => const ServerConfigScreen(),
      ),
      GoRoute(
        path: '/whatsapp-gateway',
        builder: (context, state) => const WhatsAppGatewayScreen(),
      ),
      GoRoute(
        path: '/hardware-hub',
        builder: (context, state) => const HardwareHubScreen(),
      ),
      GoRoute(
        path: '/backup-restore',
        builder: (context, state) => const BackupRestoreScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/campus-map',
        builder: (context, state) => const CampusMapScreen(),
      ),
      GoRoute(
        path: '/ppdb',
        builder: (context, state) => const PpdbScreen(),
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      final authState = ref.read(authProvider);
      final isAuthenticated = authState.isAuthenticated;
      final location = state.matchedLocation;
      final isPublic = location == '/login' ||
          location == '/select-school' ||
          location == '/ppdb';

      if (!isAuthenticated && !isPublic) {
        return '/login';
      }

      if (isAuthenticated && (location == '/login' || location == '/select-school')) {
        return '/dashboard';
      }

      // Role-Based Route Guards (cegah akses langsung via URL ke modul administratif)
      if (isAuthenticated) {
        final role = (authState.user?.role ?? '').toUpperCase();
        if (role != 'SUPER_ADMIN') {
          const Map<String, Set<String>> restrictedRoutes = {
            '/master-data': {'ADMIN_SEKOLAH', 'KEPALA_SEKOLAH', 'OPERATOR', 'KTU', 'WAKA_KURIKULUM', 'WAKA_KESISWAAN'},
            '/backup-restore': {'ADMIN_SEKOLAH', 'KEPALA_SEKOLAH'},
            '/server-config': {'ADMIN_SEKOLAH', 'KEPALA_SEKOLAH', 'OPERATOR'},
            '/dapodik-sync': {'ADMIN_SEKOLAH', 'KEPALA_SEKOLAH', 'OPERATOR', 'KTU', 'WAKA_KURIKULUM'},
            '/hardware-hub': {'ADMIN_SEKOLAH', 'KEPALA_SEKOLAH', 'OPERATOR', 'SATPAM', 'TEKNISI_LABORAN'},
            '/whatsapp-gateway': {
              'ADMIN_SEKOLAH', 'KEPALA_SEKOLAH', 'WAKA_KURIKULUM', 'WAKA_KESISWAAN',
              'WAKA_HUMAS', 'WAKA_SARPRAS', 'BENDAHARA', 'KTU', 'OPERATOR', 'GURU', 'WALI_KELAS', 'GURU_BK', 'KOORDINATOR_BK',
            },
            '/keuangan': {'ADMIN_SEKOLAH', 'KEPALA_SEKOLAH', 'BENDAHARA', 'KTU', 'OPERATOR', 'WALI_KELAS', 'SISWA', 'ORANG_TUA'},
            '/ktu': {'ADMIN_SEKOLAH', 'KEPALA_SEKOLAH', 'KTU', 'STAF_TU', 'OPERATOR', 'BENDAHARA', 'WAKA_KURIKULUM', 'WAKA_KESISWAAN', 'WAKA_HUMAS', 'WAKA_SARPRAS'},
          };

          final allowed = restrictedRoutes[location];
          if (allowed != null && !allowed.contains(role)) {
            return '/dashboard';
          }
        }
      }

      return null;
    },
  );
});
