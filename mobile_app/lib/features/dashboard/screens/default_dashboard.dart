import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../auth/models/user_model.dart';
import '../widgets/quick_stat_card.dart';

class DefaultDashboard extends StatelessWidget {
  final UserModel user;

  const DefaultDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final role = user.role;
    final statCards = _buildRoleStatCards(context, role);
    final quickActions = _buildRoleQuickActions(context, role);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Profil Pengguna & Role
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: _getRoleGradient(role),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        user.roleDisplayLabel.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const Icon(Icons.verified, color: Colors.white70, size: 20),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  user.nama,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.tenant?.nama ?? 'SMK SAS 1 Jakarta • SIM-SMK Super App',
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Tombol Tindakan Cepat (Quick Actions)
          if (quickActions.isNotEmpty) ...[
            Text(
              'Aksi Cepat & Modul Utama ${user.roleDisplayLabel}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: quickActions.map((action) {
                return ElevatedButton.icon(
                  onPressed: action['onTap'] as VoidCallback,
                  icon: Icon(action['icon'] as IconData, size: 18),
                  label: Text(action['title'] as String),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: action['color'] as Color? ?? AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          // Ringkasan Statistik Khusus Role
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Indikator & Layanan Khusus ${user.roleDisplayLabel}',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () => context.push('/master-data'),
                child: const Text('Master Data →', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          GridView.count(
            crossAxisCount: Responsive.getGridCount(context, mobile: 2, tablet: 2, desktop: 4, widescreen: 4),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: Responsive.isDesktop(context) ? 1.4 : 1.25,
            children: statCards,
          ),

          const SizedBox(height: 28),
          _buildAttendanceAndTelemetrySection(context),
        ],
      ),
    );
  }

  Widget _buildAttendanceAndTelemetrySection(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'MONITORING & AKTIVITAS SEKOLAH HARI INI',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
                SizedBox(height: 3),
                Text(
                  'Data presensi real-time GPS Kromengan, tap RFID gerbang, dan log aktivitas 32 divisi',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF86EFAC)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.fiber_manual_record, color: Color(0xFF16A34A), size: 10),
                  SizedBox(width: 6),
                  Text(
                    'LIVE TELEMETRY',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Dua Kolom: Grafik Kehadiran (Kiri) & Feed Aktivitas (Kanan)
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: _buildAttendanceCard(context)),
              const SizedBox(width: 16),
              Expanded(flex: 5, child: _buildActivityTimelineCard(context)),
            ],
          )
        else ...[
          _buildAttendanceCard(context),
          const SizedBox(height: 16),
          _buildActivityTimelineCard(context),
        ],

        const SizedBox(height: 20),

        // Status Layanan Sistem & Database
        _buildSystemInfrastructureBar(context),
      ],
    );
  }

  Widget _buildAttendanceCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.pie_chart_outline_rounded, color: AppColors.primary, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Statistik Presensi Hari Ini',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Kromengan • 29 Sept',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Ringkasan Persentase & Progress Donut Visual
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 68,
                      height: 68,
                      child: CircularProgressIndicator(
                        value: 0.942,
                        strokeWidth: 8,
                        backgroundColor: const Color(0xFFE2E8F0),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text('94.2%', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                        Text('Hadir', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Total 422 dari 448 Siswa Hadir',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Guru & GTK: 36 / 36 Hadir (100% Sempurna)',
                        style: TextStyle(fontSize: 11, color: Color(0xFF059669), fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Geofence GPS Radius 150m Aktif di Titik Sekolah',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Detail Baris Metrik Kehadiran
          _buildAttendanceBarItem('Hadir Tepat Waktu', '422 Siswa', 0.942, const Color(0xFF10B981)),
          const SizedBox(height: 10),
          _buildAttendanceBarItem('Hadir Terlambat (<15 mnt)', '16 Siswa', 0.036, const Color(0xFFF59E0B)),
          const SizedBox(height: 10),
          _buildAttendanceBarItem('Izin / Sakit (UKS/Surat)', '8 Siswa', 0.018, const Color(0xFF3B82F6)),
          const SizedBox(height: 10),
          _buildAttendanceBarItem('Tanpa Keterangan (Alpha)', '2 Siswa', 0.004, const Color(0xFFEF4444)),

          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Action Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () => context.push('/rekap-absensi'),
                icon: const Icon(Icons.table_chart_outlined, size: 16),
                label: const Text('Buka Rekap Matriks', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Mengunduh Laporan Rekap Presensi Harian PDF...'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 16, color: Color(0xFFDC2626)),
                label: const Text('Export PDF', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFDC2626))),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFFECACA)),
                  backgroundColor: const Color(0xFFFEF2F2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceBarItem(String label, String count, double ratio, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            Text('$count (${(ratio * 100).toStringAsFixed(1)}%)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityTimelineCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.history_edu_outlined, color: AppColors.primary, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Feed Aktivitas Terkini',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Semua Divisi',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Timeline Items
          _buildTimelineItem(
            time: '07:15',
            category: 'POS GERBANG',
            categoryColor: const Color(0xFF1E293B),
            actor: 'Pak Slamet (Satpam)',
            title: 'Kunjungan Tamu Industri PT Astra Honda Motor',
            detail: 'Mencatat 2 tamu untuk supervisi bengkel sertifikasi AHM.',
            icon: Icons.shield_outlined,
          ),
          const SizedBox(height: 12),
          _buildTimelineItem(
            time: '07:45',
            category: 'TUGAS KBM',
            categoryColor: const Color(0xFF4F46E5),
            actor: 'Eko Wahyudi, S.Pd. (Guru)',
            title: 'Menerbitkan Tugas: Rangkaian Listrik Motor',
            detail: 'Tugas kelas X TBSM 1 siap dikerjakan siswa di aplikasi.',
            icon: Icons.assignment_outlined,
          ),
          const SizedBox(height: 12),
          _buildTimelineItem(
            time: '08:10',
            category: 'KANTIN SEHAT',
            categoryColor: const Color(0xFFF97316),
            actor: 'Bu Sri (Kantin)',
            title: 'Transaksi Kasir SAS Pay Rp 15.000',
            detail: 'Pembayaran non-tunai menu sehat via tap kartu RFID siswa.',
            icon: Icons.fastfood_outlined,
          ),
          const SizedBox(height: 12),
          _buildTimelineItem(
            time: '08:35',
            category: 'TEFA BENGKEL',
            categoryColor: const Color(0xFF0D9488),
            actor: 'Surono (Kepala Bengkel)',
            title: 'Pemeriksaan QC Servis Honda Vario 125',
            detail: 'SPK Servis nopol N 4521 DW selesai & siap diambil pelanggan.',
            icon: Icons.build_circle_outlined,
          ),
          const SizedBox(height: 12),
          _buildTimelineItem(
            time: '09:00',
            category: 'PERSURATAN',
            categoryColor: const Color(0xFFEC4899),
            actor: 'Devi Anggraeni (TU)',
            title: 'Cetak Surat Keterangan Siswa Aktif',
            detail: 'Penerbitan surat keterangan dinas siswa No. 421/105/SMK-DW/2026.',
            icon: Icons.description_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required String time,
    required String category,
    required Color categoryColor,
    required String actor,
    required String title,
    required String detail,
    required IconData icon,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Jam
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            time,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
          ),
        ),
        const SizedBox(width: 10),

        // Icon Circle
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: categoryColor.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: categoryColor, size: 14),
        ),
        const SizedBox(width: 10),

        // Detail Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: categoryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: categoryColor),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '• $actor',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 1),
              Text(
                detail,
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSystemInfrastructureBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _buildInfraPill(Icons.storage, 'PostgreSQL 16', 'Normal (Port 5435)', const Color(0xFF10B981)),
          _buildInfraPill(Icons.cloud_sync, 'Dapodik 2025.c', 'Web Service Siap', const Color(0xFF10B981)),
          _buildInfraPill(Icons.security, 'Auto-Backup DB', 'Terjadwal 24 Jam', const Color(0xFF10B981)),
          _buildInfraPill(Icons.chat, 'WhatsApp Gateway', 'Engine Terhubung', const Color(0xFF10B981)),
        ],
      ),
    );
  }

  Widget _buildInfraPill(IconData icon, String title, String status, Color statusColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF64748B)),
        const SizedBox(width: 6),
        Text('$title: ', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor)),
      ],
    );
  }

  LinearGradient _getRoleGradient(String role) {
    if (role == 'BENDAHARA') {
      return const LinearGradient(colors: [Color(0xFF047857), Color(0xFF065F46)]);
    } else if (role == 'OPERATOR' || role == 'SUPER_ADMIN' || role == 'ADMIN_SEKOLAH') {
      return const LinearGradient(colors: [Color(0xFF1E3A8A), Color(0xFF0F172A)]);
    } else if (role.contains('BENGKEL') || role.contains('TSM')) {
      return const LinearGradient(colors: [Color(0xFF475569), Color(0xFF1E293B)]);
    } else if (role.contains('PERPUS')) {
      return const LinearGradient(colors: [Color(0xFF0284C7), Color(0xFF0369A1)]);
    } else if (role.contains('BK')) {
      return const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF6D28D9)]);
    } else if (role == 'PETUGAS_KANTIN') {
      return const LinearGradient(colors: [Color(0xFFD97706), Color(0xFFB45309)]);
    } else if (role == 'PETUGAS_UKS') {
      return const LinearGradient(colors: [Color(0xFFDC2626), Color(0xFF991B1B)]);
    } else {
      return AppColors.primaryGradient;
    }
  }

  List<Map<String, dynamic>> _buildRoleQuickActions(BuildContext context, String role) {
    switch (role) {
      case 'BENDAHARA':
        return [
          {'title': 'Buka Modul Keuangan', 'icon': Icons.account_balance_wallet, 'color': const Color(0xFF047857), 'onTap': () => context.push('/keuangan')},
          {'title': 'Verifikasi SPJ Berkas', 'icon': Icons.receipt_long, 'color': const Color(0xFFD97706), 'onTap': () => context.push('/keuangan')},
          {'title': 'Pajak & Tutup Buku', 'icon': Icons.fact_check, 'color': const Color(0xFF2563EB), 'onTap': () => context.push('/keuangan')},
          {'title': 'E-Wallet SAS Pay', 'icon': Icons.wallet, 'color': const Color(0xFF0D9488), 'onTap': () => context.push('/ewallet')},
        ];
      case 'OPERATOR':
        return [
          {'title': 'Sinkronisasi Dapodik', 'icon': Icons.cloud_sync, 'color': const Color(0xFF2563EB), 'onTap': () => context.push('/dapodik-sync')},
          {'title': 'Master Data Hub', 'icon': Icons.storage, 'color': const Color(0xFF0F172A), 'onTap': () => context.push('/master-data')},
          {'title': 'Rekap Absensi', 'icon': Icons.analytics, 'color': const Color(0xFF6366F1), 'onTap': () => context.push('/rekap-absensi')},
        ];
      case 'KTU':
      case 'STAF_TU':
        return [
          {'title': 'Cetak 50 Surat Resmi', 'icon': Icons.print, 'color': const Color(0xFFD946EF), 'onTap': () => context.push('/cetak-surat')},
          {'title': 'Agenda Verbal Surat', 'icon': Icons.mark_email_read, 'color': const Color(0xFFD97706), 'onTap': () => context.push('/ktu')},
          {'title': 'Master Data GTK & Staf', 'icon': Icons.group, 'color': AppColors.primary, 'onTap': () => context.push('/master-data')},
        ];
      case 'WALI_KELAS':
        return [
          {'title': 'Wali Kelas Hub', 'icon': Icons.supervised_user_circle, 'color': const Color(0xFF7C3AED), 'onTap': () => context.push('/wali-kelas')},
          {'title': 'e-Rapor Kurikulum Merdeka', 'icon': Icons.grade, 'color': const Color(0xFF8B5CF6), 'onTap': () => context.push('/rapor')},
          {'title': 'Absen Mapel Kelas', 'icon': Icons.checklist, 'color': AppColors.primary, 'onTap': () => context.push('/absen-mapel')},
        ];
      case 'GURU_BK':
      case 'KOORDINATOR_BK':
        return [
          {'title': 'Kesiswaan & BK Hub', 'icon': Icons.psychology, 'color': const Color(0xFFD946EF), 'onTap': () => context.push('/bk')},
          {'title': 'Cetak Surat Panggilan', 'icon': Icons.print, 'color': const Color(0xFFEC4899), 'onTap': () => context.push('/cetak-surat')},
          {'title': 'Chat Konseling Siswa', 'icon': Icons.chat, 'color': const Color(0xFF6366F1), 'onTap': () => context.push('/chat')},
        ];
      case 'KEPALA_BENGKEL':
      case 'KAPROG_TSM':
        return [
          {'title': 'Bengkel TSM TEFA', 'icon': Icons.build_circle, 'color': const Color(0xFF475569), 'onTap': () => context.push('/bengkel')},
          {'title': 'Prakerin DUDI (Magang)', 'icon': Icons.apartment, 'color': const Color(0xFFEA580C), 'onTap': () => context.push('/prakerin')},
          {'title': 'Marketplace Siswa', 'icon': Icons.storefront, 'color': const Color(0xFFCA8A04), 'onTap': () => context.push('/marketplace')},
        ];
      case 'KEPALA_LAB_KOMPUTER':
        return [
          {'title': 'Lab Komputer TKJ', 'icon': Icons.computer, 'color': const Color(0xFF0284C7), 'onTap': () => context.push('/lab-komputer')},
          {'title': 'Server CBT & Ujian', 'icon': Icons.assignment_turned_in, 'color': const Color(0xFF4F46E5), 'onTap': () => context.push('/cbt-exam')},
          {'title': 'Helpdesk Sarpras IT', 'icon': Icons.support_agent, 'color': const Color(0xFF10B981), 'onTap': () => context.push('/helpdesk')},
        ];
      case 'KEPALA_LAB_IPAS':
        return [
          {'title': 'Lab IPAS Sains', 'icon': Icons.biotech, 'color': const Color(0xFF0F766E), 'onTap': () => context.push('/lab-ipas')},
          {'title': 'Projek PjBL Lingkungan', 'icon': Icons.eco, 'color': const Color(0xFF16A34A), 'onTap': () => context.push('/lab-ipas')},
          {'title': 'Helpdesk Sarpras', 'icon': Icons.support_agent, 'color': const Color(0xFFD97706), 'onTap': () => context.push('/helpdesk')},
        ];
      case 'TEKNISI_LABORAN':
        return [
          {'title': 'Lab Komputer (TKJ)', 'icon': Icons.computer, 'color': const Color(0xFF0284C7), 'onTap': () => context.push('/lab-komputer')},
          {'title': 'Lab IPAS (Sains)', 'icon': Icons.biotech, 'color': const Color(0xFF0F766E), 'onTap': () => context.push('/lab-ipas')},
          {'title': 'Helpdesk Sarpras', 'icon': Icons.support_agent, 'color': const Color(0xFF10B981), 'onTap': () => context.push('/helpdesk')},
        ];
      case 'KEPALA_PERPUSTAKAAN':
      case 'PETUGAS_PERPUSTAKAAN':
        return [
          {'title': 'Buka Modul Perpustakaan', 'icon': Icons.local_library, 'color': AppColors.info, 'onTap': () => context.push('/perpus')},
          {'title': 'Sinkron Buku Dapodik', 'icon': Icons.cloud_sync, 'color': const Color(0xFF2563EB), 'onTap': () => context.push('/dapodik-sync')},
          {'title': 'Scan RFID Anggota', 'icon': Icons.contactless, 'color': AppColors.accent, 'onTap': () => context.push('/rfid-scan')},
        ];
      case 'PETUGAS_KANTIN':
        return [
          {'title': 'Kasir Kantin Sehat', 'icon': Icons.fastfood, 'color': const Color(0xFFF97316), 'onTap': () => context.push('/kantin')},
          {'title': 'Tap E-Wallet SAS Pay', 'icon': Icons.wallet, 'color': const Color(0xFF10B981), 'onTap': () => context.push('/ewallet')},
        ];
      case 'PETUGAS_UKS':
        return [
          {'title': 'Klinik Medis UKS', 'icon': Icons.health_and_safety, 'color': const Color(0xFFEF4444), 'onTap': () => context.push('/uks')},
          {'title': 'Master Siswa', 'icon': Icons.badge, 'color': AppColors.primary, 'onTap': () => context.push('/master-data')},
        ];
      case 'ORANG_TUA':
        return [
          {'title': 'Pantau Kehadiran GPS', 'icon': Icons.location_on, 'color': AppColors.primary, 'onTap': () => context.push('/absen-gps')},
          {'title': 'Tagihan Tahunan (Panen)', 'icon': Icons.receipt, 'color': const Color(0xFF059669), 'onTap': () => context.push('/keuangan')},
          {'title': 'Lihat e-Rapor Anak', 'icon': Icons.grade, 'color': const Color(0xFF8B5CF6), 'onTap': () => context.push('/rapor')},
        ];
      case 'ALUMNI':
        return [
          {'title': 'Tracer Study BMW', 'icon': Icons.school, 'color': const Color(0xFF8B5CF6), 'onTap': () => context.push('/alumni')},
          {'title': 'Loker BKK Industri', 'icon': Icons.work, 'color': const Color(0xFF0D9488), 'onTap': () => context.push('/alumni')},
          {'title': 'Cetak Legalitas Ijazah', 'icon': Icons.print, 'color': const Color(0xFFEC4899), 'onTap': () => context.push('/cetak-surat')},
        ];
      case 'SOPIR':
        return [
          {'title': 'Armada Bus Sekolah', 'icon': Icons.directions_bus, 'color': const Color(0xFF0891B2), 'onTap': () => context.push('/transportasi')},
          {'title': 'Live Trip & Log Rute', 'icon': Icons.map, 'color': const Color(0xFF0D9488), 'onTap': () => context.push('/transportasi')},
        ];
      default:
        return [
          {'title': 'Master Data Hub', 'icon': Icons.storage, 'color': const Color(0xFF0F172A), 'onTap': () => context.push('/master-data')},
          {'title': 'Sinkron Dapodik', 'icon': Icons.cloud_sync, 'color': const Color(0xFF2563EB), 'onTap': () => context.push('/dapodik-sync')},
          {'title': 'Cetak Dokumen', 'icon': Icons.print, 'color': const Color(0xFFEC4899), 'onTap': () => context.push('/cetak-surat')},
        ];
    }
  }

  List<Widget> _buildRoleStatCards(BuildContext context, String role) {
    switch (role) {
      case 'BENDAHARA':
        return [
          QuickStatCard(
            title: 'Kas & BKU Sekolah',
            value: 'Rp 284 Jt',
            subtitle: 'Buku Kas Umum Realtime',
            icon: Icons.account_balance_wallet_outlined,
            color: const Color(0xFF059669),
            onTap: () => context.push('/keuangan'),
          ),
          QuickStatCard(
            title: 'Tagihan Musim Panen',
            value: 'Kopi & Tebu',
            subtitle: 'Bebas SPP Bulanan Wali Murid',
            icon: Icons.agriculture_outlined,
            color: const Color(0xFFD97706),
            onTap: () => context.push('/keuangan'),
          ),
          QuickStatCard(
            title: 'Verifikasi SPJ Berkas',
            value: '98% Lengkap',
            subtitle: 'Kuitansi, Nota & Faktur Pengadaan',
            icon: Icons.receipt_long_outlined,
            color: const Color(0xFF2563EB),
            onTap: () => context.push('/keuangan'),
          ),
          QuickStatCard(
            title: 'Pajak & Tutup Buku',
            value: 'Rp 4.2 Jt',
            subtitle: 'PPh 21/23/PPN Siap Setor',
            icon: Icons.fact_check_outlined,
            color: const Color(0xFF7C3AED),
            onTap: () => context.push('/keuangan'),
          ),
        ];

      case 'OPERATOR':
        return [
          QuickStatCard(
            title: 'Web Service Dapodik',
            value: '100% Selaras',
            subtitle: 'Versi 2025.c Terkoneksi',
            icon: Icons.cloud_done_outlined,
            color: const Color(0xFF2563EB),
            onTap: () => context.push('/dapodik-sync'),
          ),
          QuickStatCard(
            title: 'Data Siswa Induk',
            value: '724 Siswa',
            subtitle: 'Sinkron NISN Kemdikbud',
            icon: Icons.people_alt_outlined,
            color: const Color(0xFF059669),
            onTap: () => context.push('/master-data'),
          ),
          QuickStatCard(
            title: 'Guru & GTK Terdata',
            value: '49 Orang',
            subtitle: 'NUPTK & NIP Lengkap',
            icon: Icons.badge_outlined,
            color: const Color(0xFF7C3AED),
            onTap: () => context.push('/master-data'),
          ),
          QuickStatCard(
            title: 'Sarpras Buku Perpus',
            value: '1.250 Eksemplar',
            subtitle: 'Katalog Sarpras Dapodik',
            icon: Icons.menu_book_outlined,
            color: const Color(0xFFD97706),
            onTap: () => context.push('/perpus'),
          ),
        ];

      case 'KTU':
      case 'STAF_TU':
        return [
          QuickStatCard(
            title: 'Template Surat Resmi',
            value: '50 Jenis',
            subtitle: 'Format Standar Kedinasan A4',
            icon: Icons.print_outlined,
            color: const Color(0xFFEC4899),
            onTap: () => context.push('/cetak-surat'),
          ),
          QuickStatCard(
            title: 'Buku Agenda Verbal',
            value: 'Surat Masuk/Keluar',
            subtitle: 'Nomor Registrasi Otomatis',
            icon: Icons.mark_email_read_outlined,
            color: const Color(0xFFD97706),
            onTap: () => context.push('/ktu'),
          ),
          QuickStatCard(
            title: 'Disposisi Kepala Sekolah',
            value: '3 Baru',
            subtitle: 'Perlu ditindaklanjuti',
            icon: Icons.assignment_turned_in_outlined,
            color: const Color(0xFF0D9488),
            onTap: () => context.push('/ktu'),
          ),
          QuickStatCard(
            title: 'Master Staf & GTK',
            value: '49 Staf',
            subtitle: 'Kepegawaian Aktif',
            icon: Icons.groups_outlined,
            color: AppColors.primary,
            onTap: () => context.push('/master-data'),
          ),
        ];

      case 'WALI_KELAS':
        return [
          QuickStatCard(
            title: 'Komando Rombel',
            value: '36 Siswa',
            subtitle: 'Kelas Binaan Anda',
            icon: Icons.supervised_user_circle_outlined,
            color: const Color(0xFF7C3AED),
            onTap: () => context.push('/wali-kelas'),
          ),
          QuickStatCard(
            title: 'e-Rapor Merdeka',
            value: 'Leger Siap',
            subtitle: 'Nilai TP & Catatan Proses',
            icon: Icons.grade_outlined,
            color: const Color(0xFF8B5CF6),
            onTap: () => context.push('/rapor'),
          ),
          QuickStatCard(
            title: 'Kehadiran Rombel',
            value: '97.2%',
            subtitle: '35 Hadir, 1 Izin Sakit',
            icon: Icons.checklist_rtl_rounded,
            color: AppColors.success,
            onTap: () => context.push('/rekap-absensi'),
          ),
          QuickStatCard(
            title: 'Rujukan Siswa BK',
            value: '1 Kasus',
            subtitle: 'Konseling Keterlambatan',
            icon: Icons.psychology_outlined,
            color: AppColors.error,
            onTap: () => context.push('/bk'),
          ),
        ];

      case 'GURU_BK':
      case 'KOORDINATOR_BK':
        return [
          QuickStatCard(
            title: 'Poin Pelanggaran',
            value: 'Buku Saku',
            subtitle: 'Tertib & Disiplin Siswa',
            icon: Icons.warning_amber_rounded,
            color: AppColors.error,
            onTap: () => context.push('/bk'),
          ),
          QuickStatCard(
            title: 'Sesi Konseling',
            value: '8 Sesi',
            subtitle: 'Bimbingan Siswa Aktif',
            icon: Icons.psychology_outlined,
            color: const Color(0xFFD946EF),
            onTap: () => context.push('/bk'),
          ),
          QuickStatCard(
            title: 'Panggilan Orang Tua',
            value: 'Format A4',
            subtitle: 'Surat Resmi Otomatis',
            icon: Icons.print_outlined,
            color: const Color(0xFFEC4899),
            onTap: () => context.push('/cetak-surat'),
          ),
          QuickStatCard(
            title: 'Direktori Siswa',
            value: '724 Siswa',
            subtitle: 'Profil & Kontak Keluarga',
            icon: Icons.family_restroom_outlined,
            color: AppColors.info,
            onTap: () => context.push('/master-data'),
          ),
        ];

      case 'KEPALA_BENGKEL':
      case 'KAPROG_TSM':
        return [
          QuickStatCard(
            title: 'Bengkel TEFA TSM',
            value: 'Servis Aktif',
            subtitle: 'Unit Produksi Kejuruan',
            icon: Icons.build_circle_outlined,
            color: const Color(0xFF475569),
            onTap: () => context.push('/bengkel'),
          ),
          QuickStatCard(
            title: 'Siswa PKL Industri',
            value: '142 Siswa',
            subtitle: 'Mitra DUDI Bengkel AHASS',
            icon: Icons.apartment_outlined,
            color: const Color(0xFFEA580C),
            onTap: () => context.push('/prakerin'),
          ),
          QuickStatCard(
            title: 'Stok Suku Cadang',
            value: 'Pelumas & Part',
            subtitle: 'Inventaris Bengkel Motor',
            icon: Icons.inventory_2_outlined,
            color: const Color(0xFF059669),
            onTap: () => context.push('/bengkel'),
          ),
          QuickStatCard(
            title: 'Marketplace Produk',
            value: 'TEFA Siswa',
            subtitle: 'Jasa & Karya Otomotif',
            icon: Icons.storefront_outlined,
            color: const Color(0xFFCA8A04),
            onTap: () => context.push('/marketplace'),
          ),
        ];

      case 'KEPALA_LAB_KOMPUTER':
        return [
          QuickStatCard(
            title: 'Lab PC Komputer TKJ',
            value: '36 Unit Siap',
            subtitle: 'Dual Boot & Mikrotik Rack KBM',
            icon: Icons.desktop_windows_outlined,
            color: const Color(0xFF0284C7),
            onTap: () => context.push('/lab-komputer'),
          ),
          QuickStatCard(
            title: 'Server CBT & UNBK',
            value: 'Online 100%',
            subtitle: 'Backup Database & CBT Sync',
            icon: Icons.dns_outlined,
            color: const Color(0xFF4F46E5),
            onTap: () => context.push('/lab-komputer'),
          ),
          QuickStatCard(
            title: 'Jaringan & Switch',
            value: 'Gigabit LAN',
            subtitle: 'Routerboard Mikrotik & Cisco',
            icon: Icons.hub_outlined,
            color: const Color(0xFF0D9488),
            onTap: () => context.push('/lab-komputer'),
          ),
          QuickStatCard(
            title: 'Kesiapan UKK TKJ',
            value: 'Verifikasi LSP',
            subtitle: 'Topologi & Toolset Lengkap',
            icon: Icons.verified_outlined,
            color: const Color(0xFF16A34A),
            onTap: () => context.push('/lab-komputer'),
          ),
        ];

      case 'KEPALA_LAB_IPAS':
        return [
          QuickStatCard(
            title: 'Instrumen Sains IPAS',
            value: '15 Mikroskop',
            subtitle: 'Optik & Neraca Ohaus Terkalibrasi',
            icon: Icons.biotech_outlined,
            color: const Color(0xFF0F766E),
            onTap: () => context.push('/lab-ipas'),
          ),
          QuickStatCard(
            title: 'Bahan Kimia & MSDS',
            value: 'K3 Terstandar',
            subtitle: 'Lemari Asam & Eye Washer Siap',
            icon: Icons.science_outlined,
            color: const Color(0xFFD97706),
            onTap: () => context.push('/lab-ipas'),
          ),
          QuickStatCard(
            title: 'Projek PjBL Lingkungan',
            value: '3 Riset Aktif',
            subtitle: 'Ecoprint, Kompos, & Sampah Organik',
            icon: Icons.eco_outlined,
            color: const Color(0xFF16A34A),
            onTap: () => context.push('/lab-ipas'),
          ),
          QuickStatCard(
            title: 'Jadwal Praktikum IPAS',
            value: '12 Rombel',
            subtitle: 'Rotasi Pemakaian Ruang Lab',
            icon: Icons.calendar_month_outlined,
            color: const Color(0xFF2563EB),
            onTap: () => context.push('/lab-ipas'),
          ),
        ];

      case 'TEKNISI_LABORAN':
        return [
          QuickStatCard(
            title: 'Lab Komputer TKJ',
            value: '36 PC Siap',
            subtitle: 'Maintenance Hardware & OS',
            icon: Icons.desktop_windows_outlined,
            color: const Color(0xFF0284C7),
            onTap: () => context.push('/lab-komputer'),
          ),
          QuickStatCard(
            title: 'Lab Sains IPAS',
            value: 'Peralatan Siap',
            subtitle: 'Inventaris & Reagen Aman',
            icon: Icons.biotech_outlined,
            color: const Color(0xFF0F766E),
            onTap: () => context.push('/lab-ipas'),
          ),
          QuickStatCard(
            title: 'Helpdesk Sarpras',
            value: '3 Tiket',
            subtitle: 'Monitoring & Penanganan Kerusakan',
            icon: Icons.support_agent_outlined,
            color: const Color(0xFFD97706),
            onTap: () => context.push('/helpdesk'),
          ),
          QuickStatCard(
            title: 'Peminjaman Alat',
            value: 'Log Lab Aktif',
            subtitle: 'Pencatatan Guru & Rombel KBM',
            icon: Icons.assignment_outlined,
            color: const Color(0xFF4F46E5),
            onTap: () => context.push('/lab-komputer'),
          ),
        ];

      case 'KEPALA_PERPUSTAKAAN':
      case 'PETUGAS_PERPUSTAKAAN':
        return [
          QuickStatCard(
            title: 'Sirkulasi Buku RFID',
            value: 'Tap Kartu',
            subtitle: 'Peminjaman Mandiri Siswa',
            icon: Icons.contactless_outlined,
            color: AppColors.accent,
            onTap: () => context.push('/perpus'),
          ),
          QuickStatCard(
            title: 'Koleksi Sarpras Dapodik',
            value: '1.250 Eksemplar',
            subtitle: 'Buku Teks & Kejuruan',
            icon: Icons.auto_stories_outlined,
            color: AppColors.info,
            onTap: () => context.push('/perpus'),
          ),
          QuickStatCard(
            title: 'Sinkronisasi Dapodik',
            value: '100% Selaras',
            subtitle: 'Tarik Sarpras Buku Baru',
            icon: Icons.cloud_sync_outlined,
            color: const Color(0xFF2563EB),
            onTap: () => context.push('/dapodik-sync'),
          ),
          QuickStatCard(
            title: 'Jatuh Tempo',
            value: '3 Siswa',
            subtitle: 'Perlu Pengembalian',
            icon: Icons.alarm_outlined,
            color: AppColors.error,
            onTap: () => context.push('/perpus'),
          ),
        ];

      case 'PETUGAS_KANTIN':
        return [
          QuickStatCard(
            title: 'Kasir Kantin Sehat',
            value: 'Tap RFID',
            subtitle: 'Pembayaran Bebas Tunai',
            icon: Icons.fastfood_outlined,
            color: const Color(0xFFF97316),
            onTap: () => context.push('/kantin'),
          ),
          QuickStatCard(
            title: 'Stand Terverifikasi',
            value: '3 Stand',
            subtitle: 'Sertifikat Higiene A',
            icon: Icons.storefront_outlined,
            color: const Color(0xFF059669),
            onTap: () => context.push('/kantin'),
          ),
          QuickStatCard(
            title: 'Menu Gizi Sehat',
            value: '12 Menu',
            subtitle: 'Informasi Kalori Jelas',
            icon: Icons.restaurant_menu_outlined,
            color: const Color(0xFF0D9488),
            onTap: () => context.push('/kantin'),
          ),
          QuickStatCard(
            title: 'Transaksi E-Wallet',
            value: 'SAS Pay',
            subtitle: 'Top-up & Laporan Omset',
            icon: Icons.wallet_outlined,
            color: const Color(0xFF10B981),
            onTap: () => context.push('/ewallet'),
          ),
        ];

      case 'PETUGAS_UKS':
        return [
          QuickStatCard(
            title: 'Klinik Medis UKS',
            value: '3 Pasien',
            subtitle: 'Rawat Istirahat Hari Ini',
            icon: Icons.health_and_safety_outlined,
            color: const Color(0xFFEF4444),
            onTap: () => context.push('/uks'),
          ),
          QuickStatCard(
            title: 'Stok Obat P3K',
            value: '24 Jenis',
            subtitle: 'Kebutuhan Darurat Lengkap',
            icon: Icons.medical_services_outlined,
            color: const Color(0xFF059669),
            onTap: () => context.push('/uks'),
          ),
          QuickStatCard(
            title: 'Rekam Medis Siswa',
            value: 'Riwayat Penyakit',
            subtitle: 'Alergi & Golongan Darah',
            icon: Icons.assignment_ind_outlined,
            color: const Color(0xFF2563EB),
            onTap: () => context.push('/master-data'),
          ),
          QuickStatCard(
            title: 'Rujukan Rumah Sakit',
            value: 'Puskesmas',
            subtitle: 'MoU Faskes Resmi',
            icon: Icons.local_hospital_outlined,
            color: const Color(0xFFD97706),
            onTap: () => context.push('/uks'),
          ),
        ];

      case 'ORANG_TUA':
        return [
          QuickStatCard(
            title: 'Presensi Masuk Anak',
            value: '06:48 WIB',
            subtitle: 'GPS Radius Sekolah (Tepat Waktu)',
            icon: Icons.check_circle_outline,
            color: AppColors.success,
            onTap: () => context.push('/absen-gps'),
          ),
          QuickStatCard(
            title: 'Tagihan Bebas SPP',
            value: 'Saat Panen',
            subtitle: 'Kopi & Tebu (Non-Bulanan)',
            icon: Icons.agriculture_outlined,
            color: const Color(0xFF059669),
            onTap: () => context.push('/keuangan'),
          ),
          QuickStatCard(
            title: 'Nilai Rapor Anak',
            value: 'Rata-rata 88.8',
            subtitle: 'Kurikulum Merdeka',
            icon: Icons.grade_outlined,
            color: const Color(0xFF8B5CF6),
            onTap: () => context.push('/rapor'),
          ),
          QuickStatCard(
            title: 'Chat Guru & Walikelas',
            value: 'Konsultasi',
            subtitle: 'Komunikasi Langsung',
            icon: Icons.chat_bubble_outline,
            color: const Color(0xFF6366F1),
            onTap: () => context.push('/chat'),
          ),
        ];

      case 'ALUMNI':
        return [
          QuickStatCard(
            title: 'Tracer Study BMW',
            value: 'Kuesioner',
            subtitle: 'Bekerja / Melanjutkan / Wirausaha',
            icon: Icons.school_outlined,
            color: const Color(0xFF8B5CF6),
            onTap: () => context.push('/alumni'),
          ),
          QuickStatCard(
            title: 'Bursa Kerja BKK',
            value: 'Loker DUDI',
            subtitle: 'AHASS, Telkom & Rekanan',
            icon: Icons.work_outline,
            color: const Color(0xFF0D9488),
            onTap: () => context.push('/alumni'),
          ),
          QuickStatCard(
            title: 'Legalitas Ijazah',
            value: 'Permohonan',
            subtitle: 'Legalisir Dokumen Online',
            icon: Icons.print_outlined,
            color: const Color(0xFFEC4899),
            onTap: () => context.push('/cetak-surat'),
          ),
          QuickStatCard(
            title: 'Jaringan Alumni',
            value: '230 Rekan',
            subtitle: 'Komunitas Alumni SMK',
            icon: Icons.groups_outlined,
            color: AppColors.info,
            onTap: () => context.push('/alumni'),
          ),
        ];

      case 'SOPIR':
        return [
          QuickStatCard(
            title: 'Armada Bus Sekolah',
            value: 'Elf & HiAce',
            subtitle: '3 Kendaraan Operasional',
            icon: Icons.directions_bus_outlined,
            color: const Color(0xFF0891B2),
            onTap: () => context.push('/transportasi'),
          ),
          QuickStatCard(
            title: 'Rute Jemput Pagi',
            value: 'Rute A & B',
            subtitle: 'Kepanjen - Sumberpucung',
            icon: Icons.alt_route_outlined,
            color: const Color(0xFF0D9488),
            onTap: () => context.push('/transportasi'),
          ),
          QuickStatCard(
            title: 'Status Perjalanan',
            value: 'Tiba di Sekolah',
            subtitle: 'Live Trip Monitoring',
            icon: Icons.check_circle_outline,
            color: AppColors.success,
            onTap: () => context.push('/transportasi'),
          ),
          QuickStatCard(
            title: 'Layanan Antar Sore',
            value: '15:30 WIB',
            subtitle: 'Jadwal Kepulangan Siswa',
            icon: Icons.schedule_outlined,
            color: AppColors.accent,
            onTap: () => context.push('/transportasi'),
          ),
        ];

      default:
        return [
          QuickStatCard(
            title: 'Master Data Hub',
            value: '32 Role',
            subtitle: 'Pusat Entitas & Relasi',
            icon: Icons.storage_rounded,
            color: const Color(0xFF0F172A),
            onTap: () => context.push('/master-data'),
          ),
          QuickStatCard(
            title: 'Sinkron Dapodik',
            value: 'Web Service',
            subtitle: 'Status: 100% Selaras',
            icon: Icons.cloud_sync_outlined,
            color: const Color(0xFF2563EB),
            onTap: () => context.push('/dapodik-sync'),
          ),
          QuickStatCard(
            title: 'Cetak Dokumen',
            value: '50 Template',
            subtitle: 'Format Resmi Kedinasan',
            icon: Icons.print_outlined,
            color: const Color(0xFFEC4899),
            onTap: () => context.push('/cetak-surat'),
          ),
          QuickStatCard(
            title: 'Rekap Presensi',
            value: 'GPS & RFID',
            subtitle: 'Monitoring Realtime',
            icon: Icons.analytics_outlined,
            color: const Color(0xFF6366F1),
            onTap: () => context.push('/rekap-absensi'),
          ),
        ];
    }
  }
}

