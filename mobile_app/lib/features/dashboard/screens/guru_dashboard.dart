import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../auth/models/user_model.dart';
import '../widgets/quick_stat_card.dart';

class GuruDashboard extends StatelessWidget {
  final UserModel user;

  const GuruDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D9488), Color(0xFF059669)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'PORTAL GURU & PENGAJAR',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Icon(Icons.menu_book_rounded, color: Colors.white70),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Bpk/Ibu ${user.nama}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '3 Jadwal Mengajar Hari Ini',
                  style: TextStyle(fontSize: 14, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Action Absensi GPS Guru
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.location_on_outlined, color: AppColors.primary),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Absensi Masuk / Pulang Guru',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                      Text(
                        'Validasi Radius GPS Sekolah',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => context.push('/absen-gps'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  child: const Text('Absen', style: TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Text(
            'Menu Utama Guru',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),

          GridView.count(
            crossAxisCount: Responsive.getGridCount(context, mobile: 2, tablet: 3, desktop: 4, widescreen: 4),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: Responsive.isDesktop(context) ? 1.4 : 1.25,
            children: [
              QuickStatCard(
                title: 'Absensi Siswa Mapel',
                value: 'Kelas XI-TSM 1',
                subtitle: 'Jam ke 1-3',
                icon: Icons.checklist_rtl_rounded,
                color: AppColors.primary,
                onTap: () => context.push('/absen-mapel'),
              ),
              QuickStatCard(
                title: 'LMS & Materi',
                value: '14 Modul',
                subtitle: 'Aktif diakses siswa',
                icon: Icons.video_library_outlined,
                color: const Color(0xFF0D9488),
                onTap: () => context.push('/lms'),
              ),
              QuickStatCard(
                title: 'Tugas & Penugasan',
                value: '28 Jawaban',
                subtitle: 'Perlu dinilai',
                icon: Icons.assignment_outlined,
                color: AppColors.accent,
                onTap: () => context.push('/lms'),
              ),
              QuickStatCard(
                title: 'Tugas & Penilaian Siswa',
                value: '3 Tugas KBM',
                subtitle: 'Buat tugas & nilai siswa',
                icon: Icons.assignment_turned_in_outlined,
                color: const Color(0xFF8B5CF6),
                onTap: () => context.push('/cbt-exam'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
