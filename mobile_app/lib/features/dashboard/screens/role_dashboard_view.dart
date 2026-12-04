import 'package:flutter/material.dart';
import '../../auth/models/user_model.dart';
import 'kepsek_dashboard.dart';
import 'guru_dashboard.dart';
import 'siswa_dashboard.dart';
import 'satpam_dashboard.dart';
import 'default_dashboard.dart';

class RoleDashboardView extends StatelessWidget {
  final UserModel user;

  const RoleDashboardView({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    if (user.isKepalaSekolah || user.role.startsWith('WAKA_')) {
      return KepsekDashboard(user: user);
    } else if (user.role == 'WALI_KELAS') {
      return DefaultDashboard(user: user);
    } else if (user.isGuru) {
      return GuruDashboard(user: user);
    } else if (user.isSiswa) {
      return SiswaDashboard(user: user);
    } else if (user.isSatpam) {
      return SatpamDashboard(user: user);
    } else {
      return DefaultDashboard(user: user);
    }
  }
}
