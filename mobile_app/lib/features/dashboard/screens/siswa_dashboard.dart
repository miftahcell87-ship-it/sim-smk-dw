import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/animated_smk_mascot.dart';
import '../../auth/models/user_model.dart';
import '../widgets/quick_stat_card.dart';

class SiswaDashboard extends StatelessWidget {
  final UserModel user;

  const SiswaDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSmkMascotBanner(
            title: 'HALO, ${user.nama.toUpperCase()}! 🚀',
            subtitle: 'Selamat belajar dan praktik kejuruan! Pantau presensi, tugas LMS, dan saldo SAS Pay.',
          ),
          const SizedBox(height: 8),

          // Siswa Smart ID Card Preview (RFID Visual)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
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
                      children: [
                        const Icon(Icons.contactless_rounded, color: AppColors.accentLight, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          'SMART CARD RFID',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/images/smk_school_logo.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'AKTIF',
                            style: TextStyle(color: AppColors.success, fontSize: 10, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.nama,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'NISN: 0072819201 • Kelas XI - Rekayasa Perangkat Lunak 1',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => context.push('/profile'),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withOpacity(0.9), width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: (user.avatar != null && user.avatar!.isNotEmpty)
                                ? Image.network(
                                    user.avatar!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (ctx, err, stack) => Container(
                                      color: Colors.blueGrey,
                                      child: Center(
                                        child: Text(
                                          user.nama.isNotEmpty ? user.nama[0].toUpperCase() : 'S',
                                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
                                        ),
                                      ),
                                    ),
                                  )
                                : Container(
                                    color: Colors.blueGrey,
                                    child: Center(
                                      child: Text(
                                        user.nama.isNotEmpty ? user.nama[0].toUpperCase() : 'S',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
                                      ),
                                    ),
                                  ),
                          ),
                          Positioned(
                            bottom: -2,
                            right: -2,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Color(0xFF2563EB),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt_rounded, size: 10, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(color: Colors.white12, height: 1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SALDO E-WALLET KANTIN',
                          style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.6), fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Rp 100.000',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.accentLight),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/ewallet'),
                      icon: const Icon(Icons.qr_code, size: 16),
                      label: const Text('QR Code', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.15),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // TAGIHAN TAHUNAN & DPS (NON-SPP BULANAN)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.account_balance_wallet, color: AppColors.primaryNavy),
                        SizedBox(width: 8),
                        Text(
                          'Tagihan Tahunan & DPS',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () => context.push('/keuangan'),
                      style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                      child: const Text('Rincian', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Notice info panen
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.agriculture, size: 16, color: Color(0xFFB45309)),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Sistem Tagihan Tahunan (Bebas SPP Bulanan - Pembayaran saat Panen)',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 1. Tagihan Tahunan Block
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tagihan Tahunan 2026/2027', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('Tagihan: Rp 4.500.000', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'DICICIL (60%)',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sudah bayar: Rp 2.700.000', style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.w600)),
                    Text('Kurang bayar: Rp 1.800.000', style: TextStyle(fontSize: 11, color: Colors.orange, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: const LinearProgressIndicator(
                    value: 0.60,
                    minHeight: 8,
                    backgroundColor: Color(0xFFE2E8F0),
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                  ),
                ),
                const SizedBox(height: 6),
                const Text('Persentase pembayaran: 60.0% (Menunggu panen kopi & tebu berikutnya)', style: TextStyle(fontSize: 10, color: AppColors.textSecondary, fontStyle: FontStyle.italic)),

                const Divider(height: 24),

                // 2. DPS / Dana Pengembangan Sekolah Block
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DPS / Dana Pengembangan Sekolah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('Jalur: Gel. I (Tarif Rp 3.000.000)', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'LUNAS',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sudah bayar: Rp 3.000.000', style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                    Text('Sisa Kurang: Rp 0', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 4),
                const Text('Status: Lunas (Nilai Sudah Bayar sama dengan Nilai Gelombang I)', style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Absensi GPS Siswa Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.location_on, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text(
                          'Absensi GPS Radius Sekolah',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Dalam Radius',
                        style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Batas jam masuk: 07:15 WIB • Jarak Anda: 35 meter dari gerbang',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => GoRouter.of(context).push('/absen-gps'),
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: const Text('Absen Masuk (Selfie)'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => GoRouter.of(context).push('/absen-gps'),
                        icon: const Icon(Icons.exit_to_app, size: 18),
                        label: const Text('Absen Pulang'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Text(
            'Layanan Siswa',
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
              InkWell(
                onTap: () => context.push('/lms'),
                borderRadius: BorderRadius.circular(16),
                child: const QuickStatCard(
                  title: 'Tugas LMS',
                  value: '2 Tugas Baru',
                  subtitle: 'Deadline besok',
                  icon: Icons.assignment_outlined,
                  color: AppColors.accent,
                ),
              ),
              InkWell(
                onTap: () => context.push('/cbt-exam'),
                borderRadius: BorderRadius.circular(16),
                child: const QuickStatCard(
                  title: 'Tugas & Ujian KBM',
                  value: '3 Tugas Aktif',
                  subtitle: 'Kerjakan di aplikasi',
                  icon: Icons.assignment_turned_in_rounded,
                  color: Color(0xFF6366F1),
                ),
              ),
              InkWell(
                onTap: () => context.push('/rapor'),
                borderRadius: BorderRadius.circular(16),
                child: const QuickStatCard(
                  title: 'e-Rapor Merdeka',
                  value: 'Nilai: 88.8',
                  subtitle: 'Status: Sangat Baik',
                  icon: Icons.grade_outlined,
                  color: Color(0xFF8B5CF6),
                ),
              ),
              InkWell(
                onTap: () => context.push('/cetak-surat'),
                borderRadius: BorderRadius.circular(16),
                child: const QuickStatCard(
                  title: 'Cetak Dokumen',
                  value: 'Surat Resmi',
                  subtitle: '50+ Template Otomatis',
                  icon: Icons.print_outlined,
                  color: Color(0xFFEC4899),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
