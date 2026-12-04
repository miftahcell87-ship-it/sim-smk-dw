import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../auth/models/user_model.dart';
import '../widgets/quick_stat_card.dart';

class SatpamDashboard extends StatelessWidget {
  final UserModel user;

  const SatpamDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Security Header Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF334155), Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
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
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.security, size: 14, color: AppColors.accentLight),
                          SizedBox(width: 6),
                          Text(
                            'POS GERBANG UTAMA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.nfc_rounded, color: AppColors.accentLight),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Petugas ${user.nama}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Piket Shift Pagi • 06:00 - 14:00 WIB',
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Tap RFID Card Simulator Button
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.contactless, color: AppColors.accent, size: 28),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tap Kartu RFID / NFC',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                      Text(
                        'Pindai kartu siswa / guru di gerbang',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => context.push('/rfid-scan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Scan'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Text(
            'Statistik Gerbang Hari Ini',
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
                title: 'Siswa Masuk',
                value: '682',
                subtitle: 'Tap RFID Gerbang',
                icon: Icons.login_rounded,
                color: AppColors.success,
                onTap: () => context.push('/rfid-scan'),
              ),
              QuickStatCard(
                title: 'Tamu / Visitor',
                value: '8 Orang',
                subtitle: 'Tercatat di Pos',
                icon: Icons.person_pin_outlined,
                color: AppColors.primary,
                onTap: () => context.push('/satpam'),
              ),
              QuickStatCard(
                title: 'Siswa Terlambat',
                value: '14 Siswa',
                subtitle: 'Dicatat piket BK',
                icon: Icons.timer_outlined,
                color: AppColors.error,
                onTap: () => context.push('/bk'),
              ),
              QuickStatCard(
                title: 'Laporan Insiden',
                value: '0 Kasus',
                subtitle: 'Kondisi Aman',
                icon: Icons.verified_user_outlined,
                color: const Color(0xFF0D9488),
                onTap: () => context.push('/helpdesk'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
