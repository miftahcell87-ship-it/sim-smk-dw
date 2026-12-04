import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/models/user_model.dart';
import '../models/executive_dashboard_model.dart';
import '../providers/executive_dashboard_provider.dart';
import '../widgets/waka_program_detail_dialog.dart';

class KepsekDashboard extends ConsumerStatefulWidget {
  final UserModel user;

  const KepsekDashboard({super.key, required this.user});

  @override
  ConsumerState<KepsekDashboard> createState() => _KepsekDashboardState();
}

class _KepsekDashboardState extends ConsumerState<KepsekDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Data KPI Sekolah Vokasi SMK Terpadu
  final List<Map<String, dynamic>> _kpiList = [
    {
      'bidang': 'Akademik & Kurikulum',
      'indikator': 'Ketercapaian Target Kurikulum Merdeka & Modul Ajar',
      'target': '100%',
      'realisasi': '95.2%',
      'persen': 0.952,
      'status': 'SELESAI',
      'statusColor': const Color(0xFF10B981),
      'pic': 'Waka Kurikulum',
    },
    {
      'bidang': 'GTK & Kedisiplinan',
      'indikator': 'Kehadiran Harian Pendidik & Tenaga Kependidikan',
      'target': '≥ 98%',
      'realisasi': '98.1%',
      'persen': 0.981,
      'status': 'SELESAI',
      'statusColor': const Color(0xFF10B981),
      'pic': 'Kepala TU',
    },
    {
      'bidang': 'Kesiswaan & Karakter',
      'indikator': 'Tingkat Kehadiran & Ketertiban Tata Tertib Siswa',
      'target': '≥ 95%',
      'realisasi': '96.4%',
      'persen': 0.964,
      'status': 'SELESAI',
      'statusColor': const Color(0xFF10B981),
      'pic': 'Waka Kesiswaan & BK',
    },
    {
      'bidang': 'Prakerin / PKL Industri',
      'indikator': 'Keterlaksanaan Penempatan Siswa di Mitra DUDI',
      'target': '100%',
      'realisasi': '100% (142 Siswa)',
      'persen': 1.0,
      'status': 'SELESAI',
      'statusColor': const Color(0xFF10B981),
      'pic': 'Waka Humas / Hubin',
    },
    {
      'bidang': 'TEFA Unit Produksi',
      'indikator': 'Realisasi Target Omset Bengkel TSM & IT Solution',
      'target': 'Rp 45.000.000',
      'realisasi': 'Rp 38.250.000',
      'persen': 0.85,
      'status': 'PROSES',
      'statusColor': const Color(0xFFF59E0B),
      'pic': 'Kepala Bengkel & Lab',
    },
    {
      'bidang': 'BKK & Kesiapan Lulusan',
      'indikator': 'Tracer Study BMW (Bekerja, Melanjutkan, Wirausaha)',
      'target': '≥ 85%',
      'realisasi': '82.4%',
      'persen': 0.824,
      'status': 'PERHATIAN',
      'statusColor': const Color(0xFFEF4444),
      'pic': 'Koordinator BKK',
    },
    {
      'bidang': 'Sarana & Prasarana',
      'indikator': 'Kesiapan & Kelayakan Fasilitas Bengkel / Lab Vokasi',
      'target': '≥ 92%',
      'realisasi': '91.6%',
      'persen': 0.916,
      'status': 'PROSES',
      'statusColor': const Color(0xFFF59E0B),
      'pic': 'Waka Sarpras',
    },
    {
      'bidang': 'Keuangan & BOS/BOP',
      'indikator': 'Serapan & Realisasi Anggaran RKAS Tepat Sasaran',
      'target': '100%',
      'realisasi': '68.5% (On Track)',
      'persen': 0.685,
      'status': 'PROSES',
      'statusColor': const Color(0xFFF59E0B),
      'pic': 'Bendahara Sekolah',
    },
  ];

  // Data Evaluasi Mutu & Rencana Tindak Lanjut (RTL)
  final List<Map<String, dynamic>> _rtlList = [
    {
      'program': 'Kemitraan DUDI Kelas Industri TSM',
      'target': 'MoU Servis Resmi Bengkel AHASS Honda',
      'hasil': '25 siswa terserap magang, standar tools bengkel terverifikasi',
      'kendala': 'Kebutuhan tambahan 5 unit SST (Special Service Tools) & Torque Wrench',
      'rtl': 'Pengajuan belanja sarpras BOS tahap berikutnya & kalibrasi scanner',
      'pic': 'Kaprog TSM & Sarpras',
      'deadline': '30 Okt 2026',
      'status': 'PROSES',
      'statusColor': const Color(0xFFF59E0B),
    },
    {
      'program': 'Optimalisasi Server Ujian CBT & Bandwidth Lab TKJ',
      'target': 'Simulasi ANBK & SAS Online 100% Zero-Lag',
      'hasil': 'Server Xeon berjalan lancar pada 36 PC Klien Lab 1',
      'kendala': 'Lab 2 masih memerlukan peremajaan 4 switch gigabit',
      'rtl': 'Pengadaan switch managed & backup koneksi FO dedicated',
      'pic': 'Kepala Lab Komputer',
      'deadline': '15 Okt 2026',
      'status': 'SELESAI',
      'statusColor': const Color(0xFF10B981),
    },
    {
      'program': 'Penertiban Siswa Terlambat Berulang (Early Warning BK)',
      'target': 'Penurunan angka keterlambatan rombel hingga < 2%',
      'hasil': 'Surat panggilan otomatis via WA memangkas waktu proses 80%',
      'kendala': '5 siswa terkendala jarak tempuh dan angkutan pedesaan',
      'rtl': 'Koordinasi penyesuaian rute armada bus sekolah dengan bagian Transportasi',
      'pic': 'Waka Kesiswaan, BK & Sopir',
      'deadline': '20 Okt 2026',
      'status': 'PROSES',
      'statusColor': const Color(0xFFF59E0B),
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(executiveDashboardProvider);
    final data = dashboardAsync.value ?? ExecutiveDashboardModel.fallback();

    return RefreshIndicator(
      onRefresh: () => ref.read(executiveDashboardProvider.notifier).refresh(),
      child: Column(
        children: [
          // Tab Bar Navigasi Eksekutif
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              tabs: const [
                Tab(icon: Icon(Icons.admin_panel_settings_outlined, size: 18), text: 'Leadership MLS (4 WAKA)'),
                Tab(icon: Icon(Icons.dashboard_outlined, size: 18), text: 'SMS Operasional KBM & GTK'),
                Tab(icon: Icon(Icons.track_changes_outlined, size: 18), text: 'Matriks KPI 8 SNP'),
                Tab(icon: Icon(Icons.assignment_turned_in_outlined, size: 18), text: 'Evaluasi Mutu & RTL'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTabLeadershipMls(context, data),
                _buildTabSmsOperasional(context, data),
                _buildTabKpi(context),
                _buildTabRtl(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 1: MANAJEMEN LEADERSHIP SEKOLAH (MLS) - KOMANDO 4 WAKA (DARI GAMBAR 2)
  // =========================================================================
  Widget _buildTabLeadershipMls(BuildContext context, ExecutiveDashboardModel data) {
    final kurikulum = data.mls.waka['kurikulum'] ?? WakaPillarData(percent: 72, terlaksana: 23, proses: 6, belum: 3, logs: []);
    final kesiswaan = data.mls.waka['kesiswaan'] ?? WakaPillarData(percent: 68, terlaksana: 19, proses: 7, belum: 2, logs: []);
    final sarpras = data.mls.waka['sarpras'] ?? WakaPillarData(percent: 65, terlaksana: 17, proses: 6, belum: 3, logs: []);
    final humas = data.mls.waka['humas'] ?? WakaPillarData(percent: 70, terlaksana: 21, proses: 6, belum: 3, logs: []);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Banner MLS
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Selamat Datang,', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 2),
                    const Text(
                      'Sistem Manajemen Leadership Sekolah (MLS)',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pantau, Kelola, Evaluasi – Bersama Mewujudkan Sekolah Unggul (${data.tenant.nama})',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.calendar_today_rounded, color: Colors.white70, size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Selasa, 26 Agustus 2026 • 07:45 WIB',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 5 Metrik Ringkasan Program Kerja Tahunan
          Row(
            children: [
              Expanded(
                child: _buildMlsMetricCard(
                  'Total Program',
                  '${data.mls.ringkasan.totalProgram}',
                  'Program Tahunan',
                  Icons.assignment_outlined,
                  const Color(0xFF0284C7),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMlsMetricCard(
                  'Kegiatan Hari Ini',
                  '${data.mls.ringkasan.kegiatanHariIni}',
                  'Kegiatan Terjadwal',
                  Icons.check_box_outlined,
                  const Color(0xFF16A34A),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMlsMetricCard(
                  'Kegiatan Selesai',
                  '${data.mls.ringkasan.selesai}',
                  '${data.mls.ringkasan.selesaiPersen}% dari Total',
                  Icons.check_circle_outline,
                  const Color(0xFF7C3AED),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMlsMetricCard(
                  'Dalam Proses',
                  '${data.mls.ringkasan.proses}',
                  '${data.mls.ringkasan.prosesPersen}% dari Total',
                  Icons.hourglass_top_outlined,
                  const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMlsMetricCard(
                  'Belum Terlaksana',
                  '${data.mls.ringkasan.belum}',
                  '${data.mls.ringkasan.belumPersen}% dari Total',
                  Icons.cancel_outlined,
                  const Color(0xFFDC2626),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 4 PILAR KOMANDO WAKA (KURIKULUM, KESISWAAN, SARPRAS, HUMAS)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildWakaCard(
                  title: 'WAKA KURIKULUM',
                  percent: kurikulum.percent,
                  color: const Color(0xFF0284C7),
                  icon: Icons.school_rounded,
                  terlaksana: kurikulum.terlaksana,
                  proses: kurikulum.proses,
                  belum: kurikulum.belum,
                  logs: kurikulum.logs,
                  onDetailTap: () => WakaProgramDetailDialog.show(
                    context,
                    bidangTitle: 'WAKA KURIKULUM',
                    bidangKey: 'KURIKULUM',
                    themeColor: const Color(0xFF0284C7),
                    icon: Icons.school_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildWakaCard(
                  title: 'WAKA KESISWAAN',
                  percent: kesiswaan.percent,
                  color: const Color(0xFF16A34A),
                  icon: Icons.groups_rounded,
                  terlaksana: kesiswaan.terlaksana,
                  proses: kesiswaan.proses,
                  belum: kesiswaan.belum,
                  logs: kesiswaan.logs,
                  onDetailTap: () => WakaProgramDetailDialog.show(
                    context,
                    bidangTitle: 'WAKA KESISWAAN',
                    bidangKey: 'KESISWAAN',
                    themeColor: const Color(0xFF16A34A),
                    icon: Icons.groups_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildWakaCard(
                  title: 'WAKA SARPRAS',
                  percent: sarpras.percent,
                  color: const Color(0xFFD97706),
                  icon: Icons.apartment_rounded,
                  terlaksana: sarpras.terlaksana,
                  proses: sarpras.proses,
                  belum: sarpras.belum,
                  logs: sarpras.logs,
                  onDetailTap: () => WakaProgramDetailDialog.show(
                    context,
                    bidangTitle: 'WAKA SARPRAS',
                    bidangKey: 'SARPRAS',
                    themeColor: const Color(0xFFD97706),
                    icon: Icons.apartment_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildWakaCard(
                  title: 'WAKA HUMAS / HUBIN',
                  percent: humas.percent,
                  color: const Color(0xFF7C3AED),
                  icon: Icons.handshake_rounded,
                  terlaksana: humas.terlaksana,
                  proses: humas.proses,
                  belum: humas.belum,
                  logs: humas.logs,
                  onDetailTap: () => WakaProgramDetailDialog.show(
                    context,
                    bidangTitle: 'WAKA HUMAS / HUBIN',
                    bidangKey: 'HUMAS',
                    themeColor: const Color(0xFF7C3AED),
                    icon: Icons.handshake_rounded,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // PANEL BAWAH: BARCHART, KALENDER JAM HARIAN, DAN PENGUMUMAN RAPAT
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Barchart Keterlaksanaan
              Expanded(
                flex: 4,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Grafik Keterlaksanaan Program (Per Bidang)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 16),
                      _buildWakaProgressBar('Kurikulum', kurikulum.percent / 100, const Color(0xFF0284C7)),
                      const SizedBox(height: 12),
                      _buildWakaProgressBar('Kesiswaan', kesiswaan.percent / 100, const Color(0xFF16A34A)),
                      const SizedBox(height: 12),
                      _buildWakaProgressBar('Sarpras', sarpras.percent / 100, const Color(0xFFD97706)),
                      const SizedBox(height: 12),
                      _buildWakaProgressBar('Humas', humas.percent / 100, const Color(0xFF7C3AED)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Kalender Kegiatan Hari Ini (Jam demi Jam)
              Expanded(
                flex: 4,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('Kalender Kegiatan Hari Ini', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text('Lihat Semua →', style: TextStyle(fontSize: 11, color: Color(0xFF0284C7), fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (data.mls.jadwalHariIni.isEmpty)
                        const Text('Tidak ada kegiatan terjadwal hari ini', style: TextStyle(fontSize: 11, color: Colors.grey))
                      else
                        ...data.mls.jadwalHariIni.map((s) => _buildScheduleRow(s.tgl, s.acara, s.lokasi, s.jam)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Pengumuman Rapat Pimpinan
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.campaign, color: Color(0xFFDC2626), size: 20),
                          SizedBox(width: 8),
                          Text('Pengumuman & Informasi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data.mls.pengumumanPimpinan.judul, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF991B1B))),
                            const SizedBox(height: 4),
                            Text(
                              'Rapat Pimpinan akan dilaksanakan pada:\nHari/Tanggal : ${data.mls.pengumumanPimpinan.hariTanggal}\nWaktu : ${data.mls.pengumumanPimpinan.waktu}\nTempat : ${data.mls.pengumumanPimpinan.tempat}\nAgenda : ${data.mls.pengumumanPimpinan.agenda}',
                              style: const TextStyle(fontSize: 10, color: Color(0xFF7F1D1D), height: 1.4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline, size: 16, color: Color(0xFF0284C7)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              data.mls.pengumumanPimpinan.catatan,
                              style: const TextStyle(fontSize: 10, color: Color(0xFF475569)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 2: SISTEM MANAJEMEN SEKOLAH (SMS) - OPERASIONAL KBM & GTK (GAMBAR 1)
  // =========================================================================
  Widget _buildTabSmsOperasional(BuildContext context, ExecutiveDashboardModel data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Banner SMS (Gambar 1)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.school, color: Color(0xFF0284C7), size: 30),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SISTEM MANAJEMEN SEKOLAH (${data.tenant.nama})',
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Terintegrasi • Efektif • Transparan • Akuntabel',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${data.user.nama} • ${data.user.isOnline ? "Online" : "Offline"}',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 5 Top Stat Badges
          Row(
            children: [
              Expanded(
                child: _buildSmsBadge('Total Siswa', '${data.sms.totalSiswa}', data.sms.siswaTambahan, Icons.people, const Color(0xFF0284C7)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSmsBadge('Jumlah GTK', '${data.sms.totalGtk}', data.sms.gtkTambahan, Icons.badge, const Color(0xFF7C3AED)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSmsBadge('Kelas / Rombel', '${data.sms.totalRombel}', 'Rombel Aktif', Icons.meeting_room, const Color(0xFFD97706)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSmsBadge('Prestasi Tahun Ini', '${data.sms.totalPrestasi}', data.sms.prestasiTambahan, Icons.emoji_events, const Color(0xFF16A34A)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSmsBadge('Kehadiran Hari Ini', '${data.sms.kehadiranHariIniPersen}%', data.sms.kehadiranStatus, Icons.how_to_reg, const Color(0xFF0F766E)),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 6 PILAR MODUL OPERASIONAL SEKOLAH (GAMBAR 1)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildSmsModuleCard(
                  title: 'MANAJEMEN GTK',
                  color: const Color(0xFF0284C7),
                  icon: Icons.groups,
                  onTap: () => context.push('/master-data'),
                  items: ['Data Guru & Tendik', 'Absensi & Kinerja', 'PKB / Pelatihan', 'Penilaian Kinerja', 'Sertifikasi & Ijazah'],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSmsModuleCard(
                  title: 'PEMBELAJARAN',
                  color: const Color(0xFF16A34A),
                  icon: Icons.menu_book,
                  onTap: () => context.push('/rapor'),
                  items: ['Jadwal & Kalender', 'RPP & Materi Ajar', 'Penilaian & Tugas', 'Analisis Hasil Belajar', 'Projek & Portfolio'],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSmsModuleCard(
                  title: 'PRESTASI SISWA',
                  color: const Color(0xFFEA580C),
                  icon: Icons.emoji_events,
                  onTap: () => context.push('/bk'),
                  items: ['Prestasi Akademik', 'Prestasi Non Akademik', 'Lomba & Kejuaraan', 'Galeri Prestasi', 'Piagam & Sertifikat'],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSmsModuleCard(
                  title: 'KONSELING & BK',
                  color: const Color(0xFF7C3AED),
                  icon: Icons.psychology,
                  onTap: () => context.push('/bk'),
                  items: ['Konseling Individu', 'Bimbingan Karier', 'Masalah & Solusi', 'Catatan Perkembangan', 'Layanan Psikologis'],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSmsModuleCard(
                  title: 'PERKEMBANGAN KARIR',
                  color: const Color(0xFF0284C7),
                  icon: Icons.trending_up,
                  onTap: () => context.push('/prakerin'),
                  items: ['Minat & Bakat', 'Rencana Karier', 'Magang / PKL', 'Tracer Study', 'Lowongan & Info Kerja'],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSmsModuleCard(
                  title: 'PANTAUAN ORANG TUA',
                  color: const Color(0xFF059669),
                  icon: Icons.family_restroom,
                  onTap: () => context.push('/keuangan'),
                  items: ['Informasi Anak', 'Nilai & Kehadiran', 'Pengumuman', 'Kegiatan Sekolah', 'Komunikasi 2 Arah'],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // PANEL GRAFIK KEHADIRAN, PRESTASI TERBARU, DAN AGENDA
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Grafik Kehadiran Siswa
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('GRAFIK KEHADIRAN SISWA (Bulan Ini)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 14),
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF16A34A), width: 10),
                              ),
                              child: Center(
                                child: Text('${data.sms.kehadiranBulanIni.hadir}%\nKehadiran', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _buildDonutLegend('Hadir', '${data.sms.kehadiranBulanIni.hadir}%', const Color(0xFF16A34A)),
                            _buildDonutLegend('Izin', '${data.sms.kehadiranBulanIni.izin}%', const Color(0xFFD97706)),
                            _buildDonutLegend('Sakit', '${data.sms.kehadiranBulanIni.sakit}%', const Color(0xFFDC2626)),
                            _buildDonutLegend('Alpha', '${data.sms.kehadiranBulanIni.alpha}%', Colors.grey),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Prestasi Terbaru
              Expanded(
                flex: 4,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('PRESTASI TERBARU', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 12),
                      if (data.sms.prestasiTerbaru.isEmpty)
                        const Text('Belum ada data prestasi', style: TextStyle(fontSize: 11, color: Colors.grey))
                      else
                        ...data.sms.prestasiTerbaru.map((p) => _buildPrestasiRow(p.judul, p.tingkat, p.tanggal)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Agenda & Pengumuman
              Expanded(
                flex: 4,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('AGENDA KEGIATAN & PENGUMUMAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 12),
                      if (data.sms.agendaKegiatan.isEmpty)
                        const Text('Tidak ada agenda mendatang', style: TextStyle(fontSize: 11, color: Colors.grey))
                      else
                        ...data.sms.agendaKegiatan.map((a) => _buildAgendaItem(a.tanggalLabel, a.judul)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // RIBBON AKSES CEPAT BOTTOM BAR (GAMBAR 1)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildQuickRibbonBtn(Icons.assignment, 'Raport Digital', () => context.push('/rapor')),
                _buildQuickRibbonBtn(Icons.fact_check, 'Absensi Siswa', () => context.push('/rekap-absensi')),
                _buildQuickRibbonBtn(Icons.book, 'Jurnal Mengajar', () => context.push('/absen-mapel')),
                _buildQuickRibbonBtn(Icons.grade, 'E-Raport Nilai', () => context.push('/rapor')),
                _buildQuickRibbonBtn(Icons.local_library, 'Perpustakaan', () => context.push('/perpus')),
                _buildQuickRibbonBtn(Icons.description, 'Surat & Dokumen', () => context.push('/cetak-surat')),
                _buildQuickRibbonBtn(Icons.support_agent, 'Bantuan DW', () => context.push('/helpdesk')),
                _buildQuickRibbonBtn(Icons.qr_code_scanner, 'Scan QR Mobile', () => context.push('/rfid-scan')),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // Helper widgets untuk MLS & SMS
  Widget _buildMlsMetricCard(String title, String val, String sub, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(val, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _buildWakaCard({
    required String title,
    required int percent,
    required Color color,
    required IconData icon,
    required int terlaksana,
    required int proses,
    required int belum,
    required List<Map<String, String>> logs,
    VoidCallback? onDetailTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: color, width: 4),
                      ),
                      child: Center(
                        child: Text('$percent%', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('• Terlaksana: $terlaksana', style: const TextStyle(fontSize: 10, color: Color(0xFF16A34A), fontWeight: FontWeight.bold)),
                        Text('• Proses: $proses', style: const TextStyle(fontSize: 10, color: Color(0xFFD97706), fontWeight: FontWeight.bold)),
                        Text('• Belum: $belum', style: const TextStyle(fontSize: 10, color: Color(0xFFDC2626), fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 18),
                const Text('Kegiatan Terbaru:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                const SizedBox(height: 6),
                ...logs.map((l) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text('✓ ${l['t']}', style: const TextStyle(fontSize: 10, color: Color(0xFF334155)), overflow: TextOverflow.ellipsis)),
                          Text(l['d']!, style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8))),
                        ],
                      ),
                    )),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onDetailTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Lihat Detail', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded, size: 14),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWakaProgressBar(String label, double val, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            Text('${(val * 100).toInt()}%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: val,
            minHeight: 8,
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleRow(String tgl, String title, String room, String jam) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(6)),
            child: Text(tgl, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                Text(room, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
              ],
            ),
          ),
          Text(jam, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        ],
      ),
    );
  }

  Widget _buildSmsBadge(String title, String val, String sub, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 1),
          Text(sub, style: const TextStyle(fontSize: 9, color: Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _buildSmsModuleCard({
    required String title,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
    required List<String> items,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14)),
              ),
              child: Row(
                children: [
                  Icon(icon, color: Colors.white, size: 14),
                  const SizedBox(width: 6),
                  Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10), overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: items
                    .map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle, size: 11, color: Color(0xFF16A34A)),
                              const SizedBox(width: 4),
                              Expanded(child: Text(item, style: const TextStyle(fontSize: 9, color: Color(0xFF334155)), overflow: TextOverflow.ellipsis)),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonutLegend(String label, String pct, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
            ],
          ),
          Text(pct, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildPrestasiRow(String title, String desc, String date) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.star, color: Color(0xFFEAB308), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                Text(desc, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
              ],
            ),
          ),
          Text(date, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
        ],
      ),
    );
  }

  Widget _buildAgendaItem(String tgl, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
            child: Text(tgl, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 10, color: Color(0xFF334155)))),
        ],
      ),
    );
  }

  Widget _buildQuickRibbonBtn(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: const Color(0xFF0284C7)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
          ],
        ),
      ),
    );
  }

  // TAB 2: Matriks KPI Sekolah Vokasi
  Widget _buildTabKpi(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Pencapaian Indikator Kinerja Utama (KPI) Sekolah',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Evaluasi 8 Bidang Strategis Standar Pendidikan Vokasi SMK',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: AppColors.primary),
                    SizedBox(width: 6),
                    Text(
                      'Tahun Ajaran 2026/2027 • Ganjil',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _kpiList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final kpi = _kpiList[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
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
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                kpi['bidang'] as String,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'PIC: ${kpi['pic']}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: (kpi['statusColor'] as Color).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            kpi['status'] as String,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: kpi['statusColor'] as Color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      kpi['indikator'] as String,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Target: ${kpi['target']}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        Text(
                          'Realisasi: ${kpi['realisasi']}',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: kpi['statusColor'] as Color),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (kpi['persen'] as double).clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: const Color(0xFFF1F5F9),
                        valueColor: AlwaysStoppedAnimation<Color>(kpi['statusColor'] as Color),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // TAB 3: Evaluasi Mutu & Rencana Tindak Lanjut (RTL)
  Widget _buildTabRtl(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Siklus Evaluasi PDCA & Rencana Tindak Lanjut (RTL)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'Plan → Do → Check → Action',
                style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 14),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _rtlList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final item = _rtlList[index];
              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item['program'] as String,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: (item['statusColor'] as Color).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            item['status'] as String,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: item['statusColor'] as Color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    _buildRtlRow(Icons.flag_outlined, 'Target', item['target'] as String),
                    const SizedBox(height: 6),
                    _buildRtlRow(Icons.check_circle_outline, 'Hasil Capaian', item['hasil'] as String),
                    const SizedBox(height: 6),
                    _buildRtlRow(Icons.warning_amber_rounded, 'Kendala Lapangan', item['kendala'] as String, isWarning: true),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
                                children: [
                                  const TextSpan(text: 'RTL: ', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                                  TextSpan(text: item['rtl'] as String),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Penanggung Jawab: ${item['pic']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                        Text('Target Selesai: ${item['deadline']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRtlRow(IconData icon, String label, String value, {bool isWarning = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: isWarning ? Colors.red : const Color(0xFF64748B)),
        const SizedBox(width: 8),
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
          ),
        ),
        const Text(': ', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isWarning ? FontWeight.w600 : FontWeight.normal,
              color: isWarning ? Colors.red.shade700 : const Color(0xFF1E293B),
            ),
          ),
        ),
      ],
    );
  }
}

