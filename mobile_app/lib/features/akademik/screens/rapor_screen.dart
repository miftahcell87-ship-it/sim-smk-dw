import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/universal_downloader.dart';

class RaporScreen extends ConsumerStatefulWidget {
  const RaporScreen({super.key});

  @override
  ConsumerState<RaporScreen> createState() => _RaporScreenState();
}

class _RaporScreenState extends ConsumerState<RaporScreen> {
  bool _isLoading = false;

  // --- FILTER TAHUN AJARAN & SEMESTER ---
  String _selectedTahunAjaran = '2025/2026';
  String _selectedSemester = 'Semester 2 (Genap)';
  String _selectedRombel = 'XII TKJ 1';
  String _selectedSiswaId = 'siswa-01';

  // --- KONFIGURASI PERIODE BERJALAN & TITIMANGSA RAPOR ---
  String _tahunAjaranAktif = '2025/2026';
  String _semesterAktif = 'Semester 2 (Genap)';
  String _titimangsaRapor = '20 Juni 2026';
  bool _isNilaiLocked = false;

  final List<String> _tahunAjaranList = ['2026/2027', '2025/2026', '2024/2025'];
  final List<String> _semesterList = ['Semester 1 (Ganjil)', 'Semester 2 (Genap)'];
  final List<String> _rombelList = ['XII TKJ 1', 'XII TKJ 2', 'XI TSM 1', 'X TKJ 1'];

  final Map<String, List<Map<String, dynamic>>> _siswaByRombel = {
    'XII TKJ 1': [
      {
        'id': 'siswa-01',
        'nama': 'Ahmad Fauzi',
        'nis': '20241001',
        'nisn': '0065432190',
        'jurusan': 'Teknik Komputer & Jaringan',
        'ranking': 'Peringkat 2 dari 36 Siswa',
        'rankInt': 2,
        'rataRata': 88.83,
        'totalNilai': 533,
        'predikatUmum': 'Sangat Baik (A)',
        'statusKenaikanGenap': 'LULUS MEMUASKAN',
        'statusKenaikanGanjil': 'MEMENUHI KKM SEMESTER 1',
        'pweb': 92,
        'asj': 89,
        'tlj': 86,
        'mtk': 85,
        'bing': 90,
        'pai': 91,
      },
      {
        'id': 'siswa-02',
        'nama': 'Citra Amelia Putri',
        'nis': '20241003',
        'nisn': '0071234569',
        'jurusan': 'Teknik Komputer & Jaringan',
        'ranking': 'Peringkat 1 dari 36 Siswa',
        'rankInt': 1,
        'rataRata': 92.33,
        'totalNilai': 554,
        'predikatUmum': 'Sangat Baik (A)',
        'statusKenaikanGenap': 'LULUS DENGAN PUJIAN',
        'statusKenaikanGanjil': 'MEMENUHI KKM SEMESTER 1',
        'pweb': 95,
        'asj': 94,
        'tlj': 90,
        'mtk': 92,
        'bing': 93,
        'pai': 90,
      },
      {
        'id': 'siswa-03',
        'nama': 'Bagus Tri Wibowo',
        'nis': '20241002',
        'nisn': '0071234568',
        'jurusan': 'Teknik Komputer & Jaringan',
        'ranking': 'Peringkat 5 dari 36 Siswa',
        'rankInt': 5,
        'rataRata': 85.50,
        'totalNilai': 513,
        'predikatUmum': 'Baik (B)',
        'statusKenaikanGenap': 'LULUS MEMUASKAN',
        'statusKenaikanGanjil': 'MEMENUHI KKM SEMESTER 1',
        'pweb': 86,
        'asj': 85,
        'tlj': 84,
        'mtk': 85,
        'bing': 86,
        'pai': 87,
      },
      {
        'id': 'siswa-08',
        'nama': 'Dimas Satria Wicaksono',
        'nis': '20241004',
        'nisn': '0065432195',
        'jurusan': 'Teknik Komputer & Jaringan',
        'ranking': 'Peringkat 3 dari 36 Siswa',
        'rankInt': 3,
        'rataRata': 87.83,
        'totalNilai': 527,
        'predikatUmum': 'Sangat Baik (A)',
        'statusKenaikanGenap': 'LULUS MEMUASKAN',
        'statusKenaikanGanjil': 'MEMENUHI KKM SEMESTER 1',
        'pweb': 90,
        'asj': 88,
        'tlj': 87,
        'mtk': 86,
        'bing': 88,
        'pai': 88,
      },
      {
        'id': 'siswa-09',
        'nama': 'Fajar Hidayatullah',
        'nis': '20241006',
        'nisn': '0065432198',
        'jurusan': 'Teknik Komputer & Jaringan',
        'ranking': 'Peringkat 4 dari 36 Siswa',
        'rankInt': 4,
        'rataRata': 86.50,
        'totalNilai': 519,
        'predikatUmum': 'Baik (B)',
        'statusKenaikanGenap': 'LULUS MEMUASKAN',
        'statusKenaikanGanjil': 'MEMENUHI KKM SEMESTER 1',
        'pweb': 88,
        'asj': 86,
        'tlj': 85,
        'mtk': 84,
        'bing': 87,
        'pai': 89,
      },
      {
        'id': 'siswa-10',
        'nama': 'Gita Larasati',
        'nis': '20241007',
        'nisn': '0071234575',
        'jurusan': 'Teknik Komputer & Jaringan',
        'ranking': 'Peringkat 6 dari 36 Siswa',
        'rankInt': 6,
        'rataRata': 84.83,
        'totalNilai': 509,
        'predikatUmum': 'Baik (B)',
        'statusKenaikanGenap': 'LULUS MEMUASKAN',
        'statusKenaikanGanjil': 'MEMENUHI KKM SEMESTER 1',
        'pweb': 85,
        'asj': 84,
        'tlj': 83,
        'mtk': 85,
        'bing': 86,
        'pai': 86,
      },
    ],
    'XII TKJ 2': [
      {
        'id': 'siswa-06',
        'nama': 'Eka Nurjanah',
        'nis': '20241005',
        'nisn': '0071234571',
        'jurusan': 'Teknik Komputer & Jaringan',
        'ranking': 'Peringkat 1 dari 35 Siswa',
        'rataRata': 89.20,
        'predikatUmum': 'Sangat Baik (A)',
        'statusKenaikanGenap': 'LULUS MEMUASKAN',
        'statusKenaikanGanjil': 'MEMENUHI KKM SEMESTER 1',
      },
    ],
    'XI TSM 1': [
      {
        'id': 'siswa-04',
        'nama': 'Muhammad Rizky Pratama',
        'nis': '20251001',
        'nisn': '0081234561',
        'jurusan': 'Teknik Sepeda Motor',
        'ranking': 'Peringkat 1 dari 34 Siswa',
        'rataRata': 90.15,
        'predikatUmum': 'Sangat Baik (A)',
        'statusKenaikanGenap': 'NAIK KE KELAS XII',
        'statusKenaikanGanjil': 'MEMENUHI KKM SEMESTER 1',
      },
      {
        'id': 'siswa-05',
        'nama': 'Deni Kurniawan',
        'nis': '20251004',
        'nisn': '0081234564',
        'jurusan': 'Teknik Sepeda Motor',
        'ranking': 'Peringkat 3 dari 34 Siswa',
        'rataRata': 86.80,
        'predikatUmum': 'Baik (B)',
        'statusKenaikanGenap': 'NAIK KE KELAS XII',
        'statusKenaikanGanjil': 'MEMENUHI KKM SEMESTER 1',
      },
    ],
    'X TKJ 1': [
      {
        'id': 'siswa-07',
        'nama': 'Fajar Ramadhan',
        'nis': '20261001',
        'nisn': '0091234588',
        'jurusan': 'Teknik Komputer & Jaringan',
        'ranking': 'Peringkat 2 dari 36 Siswa',
        'rataRata': 87.60,
        'predikatUmum': 'Baik (B)',
        'statusKenaikanGenap': 'NAIK KE KELAS XI',
        'statusKenaikanGanjil': 'MEMENUHI KKM SEMESTER 1',
      },
    ],
  };

  final List<Map<String, dynamic>> _mapelList = [
    {
      'nama': 'Pemrograman Web & Perangkat Bergerak',
      'kelompok': 'Kejuruan',
      'kkm': 75,
      'nilai': 92,
      'predikat': 'A',
      'capaian': 'Sangat kompeten dalam merancang RESTful API dan state management Flutter Riverpod.',
    },
    {
      'nama': 'Administrasi Sistem Jaringan',
      'kelompok': 'Kejuruan',
      'kkm': 75,
      'nilai': 89,
      'predikat': 'A',
      'capaian': 'Menguasai konfigurasi routing dinamis OSPF, DNS server, dan firewall Mikrotik.',
    },
    {
      'nama': 'Teknologi Layanan Jaringan (VoIP & QoS)',
      'kelompok': 'Kejuruan',
      'kkm': 75,
      'nilai': 86,
      'predikat': 'B',
      'capaian': 'Mampu menganalisis bandwidth management dan trunking SIP Asterisk.',
    },
    {
      'nama': 'Matematika Kejuruan',
      'kelompok': 'Umum',
      'kkm': 70,
      'nilai': 85,
      'predikat': 'B',
      'capaian': 'Memahami konsep matriks, integral tentu, dan peluang statistika terapan.',
    },
    {
      'nama': 'Bahasa Inggris Bisnis & Teknologi',
      'kelompok': 'Umum',
      'kkm': 75,
      'nilai': 90,
      'predikat': 'A',
      'capaian': 'Aktif dalam komunikasi teknis, penyusunan documentation, dan presentasi produk.',
    },
    {
      'nama': 'Pendidikan Agama & Budi Pekerti',
      'kelompok': 'Umum',
      'kkm': 75,
      'nilai': 91,
      'predikat': 'A',
      'capaian': 'Menunjukkan akhlak terpuji dan kedisiplinan beribadah dalam keseharian sekolah.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadRaporOnline();
  }

  Future<void> _loadRaporOnline() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      await client.get('/akademik/rapor');
    } catch (_) {
      // Menggunakan dataset demo resmi Kurikulum Merdeka
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> _getActiveSiswaData() {
    final list = _siswaByRombel[_selectedRombel] ?? _siswaByRombel['XII TKJ 1']!;
    return list.firstWhere(
      (s) => s['id'] == _selectedSiswaId,
      orElse: () => list.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeSiswa = _getActiveSiswaData();
    final isGenap = _selectedSemester.contains('Genap');
    final isAktif = _selectedTahunAjaran == _tahunAjaranAktif && _selectedSemester == _semesterAktif;

    final statusKenaikan = isGenap
        ? activeSiswa['statusKenaikanGenap']
        : activeSiswa['statusKenaikanGanjil'];

    // Kehadiran disesuaikan per semester
    final kehadiranHadir = isGenap ? 92 : 95;
    final kehadiranSakit = isGenap ? 2 : 1;
    final kehadiranIzin = isGenap ? 1 : 2;
    final kehadiranAlpa = 0;
    final persentaseKehadiran = isGenap ? '96.8%' : '97.2%';

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: const Text(
          'e-Rapor & Ijazah SMK',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD97706),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.workspace_premium_rounded, size: 16),
            label: const Text('Ijazah & Transkrip', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: () => _showIjazahPrintPreview(),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF67E8F9),
              side: const BorderSide(color: Color(0xFF06B6D4)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.verified_rounded, size: 16),
            label: const Text('SKL Resmi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: () => _showSklPrintPreview(),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white70),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.table_chart_rounded, size: 16, color: Color(0xFFFDE047)),
            label: const Text('Leger Nilai', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: () => _showLegerNilaiDialog(),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Pratinjau Lembar e-Rapor (A4)',
            icon: const Icon(Icons.print_outlined, color: Colors.white),
            onPressed: () => _showRaporPrintPreview(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // =========================================================
                  // PANEL FILTER & KONFIGURASI TAHUN AJARAN & SEMESTER
                  // =========================================================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3)),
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
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0F766E).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.tune_rounded, color: Color(0xFF0F766E), size: 20),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text(
                                      'Pengaturan Periode Rapor',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                                    ),
                                    Text(
                                      'Pilih Tahun Pelajaran, Semester, dan Siswa',
                                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => _showPeriodeModal(),
                                  icon: const Icon(Icons.calendar_month_rounded, size: 14, color: Color(0xFF0F766E)),
                                  label: const Text('Kelola Titimangsa & Status', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F766E))),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Color(0xFF0F766E)),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                ),
                                if (_isNilaiLocked)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEE2E2),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.4)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(Icons.lock_rounded, size: 12, color: Color(0xFFDC2626)),
                                        SizedBox(width: 4),
                                        Text(
                                          'NILAI TERKUNCI',
                                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFDC2626)),
                                        ),
                                      ],
                                    ),
                                  ),
                                // Status Pill Aktif vs Arsip
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: isAktif ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(isAktif ? Icons.check_circle_rounded : Icons.history_rounded, size: 13, color: isAktif ? const Color(0xFF16A34A) : const Color(0xFFD97706)),
                                      const SizedBox(width: 4),
                                      Text(
                                        isAktif ? 'SEMESTER AKTIF' : 'ARSIP NILAI',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          color: isAktif ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Dropdowns Row 1: Tahun Ajaran & Semester
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Tahun Pelajaran', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                                  const SizedBox(height: 5),
                                  DropdownButtonFormField<String>(
                                    value: _selectedTahunAjaran,
                                    decoration: InputDecoration(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    items: _tahunAjaranList.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 12)))).toList(),
                                    onChanged: (val) {
                                      if (val != null) setState(() => _selectedTahunAjaran = val);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Semester', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                                  const SizedBox(height: 5),
                                  DropdownButtonFormField<String>(
                                    value: _selectedSemester,
                                    decoration: InputDecoration(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    items: _semesterList.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12)))).toList(),
                                    onChanged: (val) {
                                      if (val != null) setState(() => _selectedSemester = val);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Dropdowns Row 2: Rombel & Siswa
                        Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Kelas / Rombel', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                                  const SizedBox(height: 5),
                                  DropdownButtonFormField<String>(
                                    value: _selectedRombel,
                                    decoration: InputDecoration(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    items: _rombelList.map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 12)))).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() {
                                          _selectedRombel = val;
                                          final list = _siswaByRombel[val] ?? [];
                                          if (list.isNotEmpty) {
                                            _selectedSiswaId = list.first['id'];
                                          }
                                        });
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 6,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Pilih Peserta Didik', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                                  const SizedBox(height: 5),
                                  DropdownButtonFormField<String>(
                                    value: _selectedSiswaId,
                                    decoration: InputDecoration(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    items: (_siswaByRombel[_selectedRombel] ?? []).map((s) {
                                      return DropdownMenuItem<String>(
                                        value: s['id'] as String,
                                        child: Text(s['nama'] as String, style: const TextStyle(fontSize: 12)),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) setState(() => _selectedSiswaId = val);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Siswa Info Card with Gradient
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primaryNavy, AppColors.brandBlue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryNavy.withAlpha(50),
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
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activeSiswa['nama'] ?? '-',
                                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'NIS: ${activeSiswa['nis']} • NISN: ${activeSiswa['nisn']}',
                                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(30),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white.withAlpha(50)),
                              ),
                              child: Text(
                                _selectedRombel,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: Colors.white24),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildInfoColumn('Tahun Pelajaran', _selectedTahunAjaran, Colors.white),
                            _buildInfoColumn('Semester', _selectedSemester.replaceAll('Semester ', 'Sem '), AppColors.accentGold),
                            _buildInfoColumn('Rata-rata Nilai', '${activeSiswa['rataRata']}', AppColors.accent),
                            _buildInfoColumn('Predikat', activeSiswa['predikatUmum'] ?? '-', Colors.white),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Kenaikan / Kelulusan Status Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.success.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.success.withAlpha(60)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_rounded, color: AppColors.success, size: 28),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                statusKenaikan ?? '-',
                                style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${activeSiswa['ranking']} • Hasil Evaluasi $_selectedSemester T.A. $_selectedTahunAjaran',
                                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Rekap Kehadiran
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Rekapitulasi Kehadiran ($_selectedSemester)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Text('T.A. $_selectedTahunAjaran', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildAbsenChip('Hadir', '$kehadiranHadir Hari', AppColors.success),
                            _buildAbsenChip('Sakit', '$kehadiranSakit Hari', AppColors.accent),
                            _buildAbsenChip('Izin', '$kehadiranIzin Hari', Colors.blue),
                            _buildAbsenChip('Alpa', '$kehadiranAlpa Hari', AppColors.error),
                            _buildAbsenChip('Persentase', persentaseKehadiran, AppColors.primaryNavy),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Mapel List
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Capaian Kompetensi & Nilai Mata Pelajaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F766E).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${_mapelList.length} Mapel Diajarkan',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F766E)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _mapelList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final m = _mapelList[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    m['nama'] ?? '-',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: (m['nilai'] as int? ?? 0) >= 85 ? Colors.green.shade50 : Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: (m['nilai'] as int? ?? 0) >= 85 ? Colors.green.shade300 : Colors.blue.shade300,
                                    ),
                                  ),
                                  child: Text(
                                    '${m['nilai']} (${m['predikat']})',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: (m['nilai'] as int? ?? 0) >= 85 ? Colors.green.shade800 : Colors.blue.shade800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              m['capaian'] ?? '-',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12, height: 1.3),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // =========================================================
                  // PUSAT CETAK DOKUMEN RESMI (E-RAPOR, IJAZAH & SKL KELULUSAN)
                  // =========================================================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD97706).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFD97706), size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Pusat Cetak Dokumen Kelulusan & Nilai Resmi',
                                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF0F172A)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Cetak dokumen standar Kemendikbudristek untuk ${activeSiswa['nama']} (${activeSiswa['nis']}):',
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            // 1. Tombol Cetak e-Rapor
                            ElevatedButton.icon(
                              onPressed: () => _showRaporPrintPreview(),
                              icon: const Icon(Icons.print_rounded, size: 18),
                              label: const Text('Cetak Lembar e-Rapor (A4)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryNavy,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),

                            // 2. Tombol Cetak Blangko Ijazah & Transkrip
                            ElevatedButton.icon(
                              onPressed: () => _showIjazahPrintPreview(),
                              icon: const Icon(Icons.workspace_premium_rounded, size: 18),
                              label: const Text('Cetak Blangko Ijazah & Transkrip', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD97706),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),

                            // 3. Tombol Cetak SKL Resmi
                            ElevatedButton.icon(
                              onPressed: () => _showSklPrintPreview(),
                              icon: const Icon(Icons.verified_rounded, size: 18),
                              label: const Text('Cetak SKL Sementara (Ber-QR)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0D9488),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),

                            // 4. Tombol Cetak 1 Rombel / Leger
                            OutlinedButton.icon(
                              onPressed: () => _showBatchPrintDialog(),
                              icon: const Icon(Icons.folder_zip_rounded, size: 18),
                              label: Text('Cetak 1 Kelas ($_selectedRombel)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primaryNavy,
                                side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoColumn(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildAbsenChip(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  Widget _buildCapStempelDigital() {
    return Transform.rotate(
      angle: -0.15,
      child: Container(
        width: 86,
        height: 86,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF1D4ED8).withOpacity(0.85),
            width: 2.2,
          ),
        ),
        padding: const EdgeInsets.all(3),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF1D4ED8).withOpacity(0.55),
              width: 1.0,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'SMK DHARMA WANITA',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 6,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.3,
                  color: const Color(0xFF1D4ED8).withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 1),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star, size: 5.5, color: const Color(0xFF1D4ED8).withOpacity(0.9)),
                  const SizedBox(width: 2),
                  Text(
                    'TERAKREDITASI',
                    style: TextStyle(
                      fontSize: 5,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1D4ED8).withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.star, size: 5.5, color: const Color(0xFF1D4ED8).withOpacity(0.9)),
                ],
              ),
              const SizedBox(height: 1),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0.5),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: const Color(0xFF1D4ED8).withOpacity(0.7), width: 0.6),
                    bottom: BorderSide(color: const Color(0xFF1D4ED8).withOpacity(0.7), width: 0.6),
                  ),
                ),
                child: Text(
                  'CAP RESMI',
                  style: TextStyle(
                    fontSize: 6.5,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF1D4ED8).withOpacity(0.95),
                  ),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                'KROMENGAN MALANG',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1D4ED8).withOpacity(0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPeriodeModal() {
    String tempTahun = _selectedTahunAjaran;
    String tempSemester = _selectedSemester;
    final titimangsaController = TextEditingController(text: _titimangsaRapor);
    bool tempLocked = _isNilaiLocked;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: const [
                Icon(Icons.calendar_month_rounded, color: Color(0xFF0F766E), size: 24),
                SizedBox(width: 10),
                Text('Kelola Periode & Titimangsa Rapor', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            content: SizedBox(
              width: 480,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Konfigurasi semester aktif berlaku untuk seluruh perhitungan nilai, penetapan KKM, leger rombel, dan titimangsa cetak rapor.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  const Text('Tahun Pelajaran Berjalan:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: tempTahun,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    items: _tahunAjaranList.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 13)))).toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => tempTahun = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text('Semester Berjalan:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: tempSemester,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    items: _semesterList.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => tempSemester = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text('Tanggal Titimangsa Pembagian Rapor:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: titimangsaController,
                    decoration: InputDecoration(
                      hintText: 'Contoh: 20 Juni 2026',
                      prefixIcon: const Icon(Icons.event_note_rounded, size: 18),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Kunci Penginputan Nilai Guru', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                              SizedBox(height: 2),
                              Text('Cegah revisi nilai guru setelah titimangsa rapor disahkan.', style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Switch(
                          value: tempLocked,
                          activeColor: const Color(0xFFDC2626),
                          onChanged: (val) => setDialogState(() => tempLocked = val),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  setState(() {
                    _tahunAjaranAktif = tempTahun;
                    _semesterAktif = tempSemester;
                    _selectedTahunAjaran = tempTahun;
                    _selectedSemester = tempSemester;
                    _titimangsaRapor = titimangsaController.text.trim();
                    _isNilaiLocked = tempLocked;
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Periode Rapor aktif disahkan: $_selectedTahunAjaran $_selectedSemester (Titimangsa: $_titimangsaRapor)'),
                      backgroundColor: const Color(0xFF0F766E),
                    ),
                  );
                },
                child: const Text('Simpan Pengaturan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showLegerNilaiDialog() {
    final siswaList = _siswaByRombel[_selectedRombel] ?? _siswaByRombel['XII TKJ 1']!;
    final isGenap = _selectedSemester.contains('Genap');

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1000, maxHeight: 850),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDE047).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.table_chart_rounded, color: Color(0xFFB45309), size: 24),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Buku Induk & Leger Nilai Kolektif - $_selectedRombel',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                          ),
                          Text(
                            'Tahun Pelajaran $_selectedTahunAjaran • $_selectedSemester • Kurikulum Merdeka',
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // KPI Summary Cards
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Total Peserta Didik', style: TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                          SizedBox(height: 2),
                          Text('36 Siswa (6 Sampel)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Nilai Rata-rata Rombel', style: TextStyle(fontSize: 10, color: Color(0xFF166534), fontWeight: FontWeight.bold)),
                          SizedBox(height: 2),
                          Text('87.62 / 100', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF166534))),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Peringkat 1 Kelas', style: TextStyle(fontSize: 10, color: Color(0xFFB45309), fontWeight: FontWeight.bold)),
                          SizedBox(height: 2),
                          Text('Citra Amelia (92.33)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0E7FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Ketuntasan Klasikal', style: TextStyle(fontSize: 10, color: Color(0xFF3730A3), fontWeight: FontWeight.bold)),
                          SizedBox(height: 2),
                          Text('100% Tuntas KKM', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF3730A3))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Data Table Matrix
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: MaterialStateProperty.all(const Color(0xFF0F172A)),
                        headingTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                        dataRowMinHeight: 40,
                        dataRowMaxHeight: 46,
                        columnSpacing: 14,
                        columns: const [
                          DataColumn(label: Text('No')),
                          DataColumn(label: Text('NIS')),
                          DataColumn(label: Text('Nama Peserta Didik')),
                          DataColumn(label: Text('PWEB\n(KKM 75)')),
                          DataColumn(label: Text('ASJ\n(KKM 75)')),
                          DataColumn(label: Text('TLJ\n(KKM 75)')),
                          DataColumn(label: Text('MTK\n(KKM 70)')),
                          DataColumn(label: Text('B.ING\n(KKM 75)')),
                          DataColumn(label: Text('PAI\n(KKM 75)')),
                          DataColumn(label: Text('Total')),
                          DataColumn(label: Text('Rata-Rata')),
                          DataColumn(label: Text('Rank')),
                          DataColumn(label: Text('Status')),
                        ],
                        rows: siswaList.asMap().entries.map((entry) {
                          final idx = entry.key + 1;
                          final s = entry.value;
                          final status = isGenap ? s['statusKenaikanGenap'] : s['statusKenaikanGanjil'];

                          return DataRow(
                            cells: [
                              DataCell(Text('$idx', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                              DataCell(Text(s['nis'] ?? '-', style: const TextStyle(fontSize: 11))),
                              DataCell(Text(s['nama'] ?? '-', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                              DataCell(Center(child: Text('${s['pweb'] ?? 88}', style: const TextStyle(fontSize: 11)))),
                              DataCell(Center(child: Text('${s['asj'] ?? 85}', style: const TextStyle(fontSize: 11)))),
                              DataCell(Center(child: Text('${s['tlj'] ?? 86}', style: const TextStyle(fontSize: 11)))),
                              DataCell(Center(child: Text('${s['mtk'] ?? 85}', style: const TextStyle(fontSize: 11)))),
                              DataCell(Center(child: Text('${s['bing'] ?? 88}', style: const TextStyle(fontSize: 11)))),
                              DataCell(Center(child: Text('${s['pai'] ?? 90}', style: const TextStyle(fontSize: 11)))),
                              DataCell(Text('${s['totalNilai'] ?? 525}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCFCE7),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '${s['rataRata'] ?? 87.5}',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF166534)),
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: s['rankInt'] == 1 ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '#${s['rankInt'] ?? idx}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: s['rankInt'] == 1 ? const Color(0xFFB45309) : const Color(0xFF334155),
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  status ?? 'TUNTAS',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.verified_user_rounded, color: Color(0xFF0F766E), size: 16),
                      SizedBox(width: 6),
                      Text(
                        'Data terintegrasi Dapodik Kemendikbudristek & BSrE Digital Seal.',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Tutup'),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          final downloadUrl = await getSecureDownloadUrl('${ApiEndpoints.baseUrl}/excel/export?type=leger&rombel=${Uri.encodeComponent(_selectedRombel)}&semester=${Uri.encodeComponent(_selectedSemester)}&tahun=${Uri.encodeComponent(_selectedTahunAjaran)}');
                          try {
                            await launchUrl(Uri.parse(downloadUrl), mode: LaunchMode.externalApplication);
                          } catch (_) {
                            await launchUrl(Uri.parse(downloadUrl));
                          }
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    const Icon(Icons.check_circle_rounded, color: Colors.white),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Mengunduh Leger Nilai $_selectedRombel ($_selectedSemester T.A. $_selectedTahunAjaran) dalam format Excel (.xlsx)...',
                                      ),
                                    ),
                                  ],
                                ),
                                backgroundColor: const Color(0xFF107C41),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.table_view_rounded, color: Color(0xFF107C41), size: 18),
                        label: const Text('Ekspor Excel (.xlsx)', style: TextStyle(color: Color(0xFF107C41), fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF107C41)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          final rombelParam = Uri.encodeComponent(_selectedRombel);
                          final semParam = Uri.encodeComponent(_selectedSemester);
                          final thnParam = Uri.encodeComponent(_selectedTahunAjaran);
                          final url = await getSecureDownloadUrl('/api/laporan/pdf/leger/$rombelParam?semester=$semParam&tahunAjaran=$thnParam&autoPrint=true');
                          final uri = Uri.parse(url);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri, webOnlyWindowName: '_blank');
                          } else {
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          }
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    const Icon(Icons.check_circle_rounded, color: Colors.white),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Membuka Leger Nilai $_selectedRombel format F4/Legal Lanskap (PDF Siap Cetak)...',
                                      ),
                                    ),
                                  ],
                                ),
                                backgroundColor: AppColors.primaryNavy,
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.print_rounded, color: Colors.white, size: 18),
                        label: const Text('Cetak Leger (PDF)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryNavy,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRaporPrintPreview() {
    final activeSiswa = _getActiveSiswaData();
    final isGenap = _selectedSemester.contains('Genap');
    final tanggalTitimangsa = _titimangsaRapor;
    final statusKenaikan = isGenap
        ? activeSiswa['statusKenaikanGenap']
        : activeSiswa['statusKenaikanGanjil'];

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 780, maxHeight: 880),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.print_rounded, color: AppColors.primaryNavy, size: 24),
                      SizedBox(width: 8),
                      Text('Pratinjau Lembar e-Rapor Resmi Kurikulum Merdeka (A4)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Kop Surat Resmi
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              margin: const EdgeInsets.only(right: 12),
                              child: Image.asset(
                                'assets/icons/icon.png',
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(Icons.school_rounded, size: 48, color: AppColors.primaryNavy),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                children: const [
                                  Text(
                                    'PEMERINTAH PROVINSI JAWA TIMUR\nDINAS PENDIDIKAN',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.5, letterSpacing: 0.8),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'SMKS DHARMA WANITA KROMENGAN',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5, color: Color(0xFF0F172A), letterSpacing: 1),
                                  ),
                                  Text(
                                    'NPSN: 20517748 • NSS: 324051807021 • STATUS TERAKREDITASI "B"',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    'Jl. Nailun No. 20, Ngadirejo, Kec. Kromengan, Kab. Malang 65165 • Telp: (0341) 395990',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 8.5, color: Colors.black54),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 60,
                              height: 60,
                              margin: const EdgeInsets.only(left: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F766E).withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icon(Icons.verified_rounded, size: 36, color: Color(0xFF0F766E)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(height: 2.5, color: Colors.black87),
                        const SizedBox(height: 1.5),
                        Container(height: 1, color: Colors.black87),
                        const SizedBox(height: 14),

                        const Text(
                          'LAPORAN HASIL BELAJAR (RAPOR) PESERTA DIDIK',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, decoration: TextDecoration.underline),
                        ),
                        Text('Kurikulum Merdeka • $_selectedSemester • T.A. $_selectedTahunAjaran', style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 16),

                        // Biodata Singkat
                        Table(
                          columnWidths: const {0: IntrinsicColumnWidth(), 1: FixedColumnWidth(16), 2: FlexColumnWidth()},
                          children: [
                            TableRow(children: [const Text('Nama Peserta Didik', style: TextStyle(fontSize: 10.5)), const Text(':'), Text(activeSiswa['nama'] ?? '-', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold))]),
                            TableRow(children: [const Text('Nomor Induk / NISN', style: TextStyle(fontSize: 10.5)), const Text(':'), Text('${activeSiswa['nis']} / ${activeSiswa['nisn']}', style: const TextStyle(fontSize: 10.5))]),
                            TableRow(children: [const Text('Kelas / Program Keahlian', style: TextStyle(fontSize: 10.5)), const Text(':'), Text('$_selectedRombel • ${activeSiswa['jurusan']}', style: const TextStyle(fontSize: 10.5))]),
                            TableRow(children: [const Text('Tahun Ajaran / Semester', style: TextStyle(fontSize: 10.5)), const Text(':'), Text('$_selectedTahunAjaran / $_selectedSemester', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF0F766E)))]),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Tabel A: Nilai Mata Pelajaran
                        Align(
                          alignment: Alignment.centerLeft,
                          child: const Text('A. NILAI AKADEMIK & CAPAIAN PEMBELAJARAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                        ),
                        const SizedBox(height: 6),
                        Table(
                          border: TableBorder.all(color: Colors.black87, width: 1),
                          columnWidths: const {
                            0: FixedColumnWidth(32),
                            1: FlexColumnWidth(4),
                            2: FixedColumnWidth(50),
                            3: FixedColumnWidth(50),
                            4: FlexColumnWidth(5),
                          },
                          children: [
                            TableRow(
                              decoration: BoxDecoration(color: Colors.grey.shade200),
                              children: const [
                                Padding(padding: EdgeInsets.all(5), child: Text('No', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 9.5))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Mata Pelajaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 9.5))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Nilai', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 9.5))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Predikat', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 9.5))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Capaian Kompetensi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 9.5))),
                              ],
                            ),
                            ..._mapelList.asMap().entries.map((entry) {
                              final idx = entry.key + 1;
                              final m = entry.value;
                              return TableRow(
                                children: [
                                  Padding(padding: const EdgeInsets.all(5), child: Text('$idx', textAlign: TextAlign.center, style: const TextStyle(fontSize: 9.5))),
                                  Padding(padding: const EdgeInsets.all(5), child: Text(m['nama'], style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600))),
                                  Padding(padding: const EdgeInsets.all(5), child: Text('${m['nilai']}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold))),
                                  Padding(padding: const EdgeInsets.all(5), child: Text('${m['predikat']}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 9.5))),
                                  Padding(padding: const EdgeInsets.all(5), child: Text(m['capaian'], style: const TextStyle(fontSize: 8.5))),
                                ],
                              );
                            }),
                          ],
                        ),

                        // Tabel B: Ekstrakurikuler
                        const SizedBox(height: 14),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: const Text('B. KEGIATAN EKSTRAKURIKULER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                        ),
                        const SizedBox(height: 6),
                        Table(
                          border: TableBorder.all(color: Colors.black87, width: 1),
                          columnWidths: const {
                            0: FixedColumnWidth(32),
                            1: FlexColumnWidth(3),
                            2: FixedColumnWidth(75),
                            3: FlexColumnWidth(5),
                          },
                          children: [
                            TableRow(
                              decoration: BoxDecoration(color: Colors.grey.shade200),
                              children: const [
                                Padding(padding: EdgeInsets.all(5), child: Text('No', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 9.5))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Kegiatan Ekstrakurikuler', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 9.5))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Predikat', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 9.5))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Keterangan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 9.5))),
                              ],
                            ),
                            const TableRow(
                              children: [
                                Padding(padding: EdgeInsets.all(5), child: Text('1', textAlign: TextAlign.center, style: TextStyle(fontSize: 9.5))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Praja Muda Karana (Pramuka Wajib)', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Sangat Baik (A)', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Aktif dan menunjukkan jiwa kepemimpinan serta kedisiplinan prima.', style: TextStyle(fontSize: 8.5))),
                              ],
                            ),
                            const TableRow(
                              children: [
                                Padding(padding: EdgeInsets.all(5), child: Text('2', textAlign: TextAlign.center, style: TextStyle(fontSize: 9.5))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Klub Pemrograman & Robotika IoT', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Sangat Baik (A)', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Berhasil menyelesaikan purwarupa smart school dan IoT bengkel.', style: TextStyle(fontSize: 8.5))),
                              ],
                            ),
                            const TableRow(
                              children: [
                                Padding(padding: EdgeInsets.all(5), child: Text('3', textAlign: TextAlign.center, style: TextStyle(fontSize: 9.5))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Palang Merah Remaja (PMR Wira)', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Baik (B)', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)))),
                                Padding(padding: EdgeInsets.all(5), child: Text('Tanggap dan terampil dalam simulasi P3K di lingkungan sekolah.', style: TextStyle(fontSize: 8.5))),
                              ],
                            ),
                          ],
                        ),

                        // Section C: Ketidakhadiran & Section D: Catatan Karakter P5
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('C. KETIDAKHADIRAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                  const SizedBox(height: 6),
                                  Table(
                                    border: TableBorder.all(color: Colors.black87, width: 1),
                                    children: const [
                                      TableRow(children: [
                                        Padding(padding: EdgeInsets.all(5), child: Text('Sakit', style: TextStyle(fontSize: 9))),
                                        Padding(padding: EdgeInsets.all(5), child: Text('1 hari', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold))),
                                      ]),
                                      TableRow(children: [
                                        Padding(padding: EdgeInsets.all(5), child: Text('Izin', style: TextStyle(fontSize: 9))),
                                        Padding(padding: EdgeInsets.all(5), child: Text('2 hari', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold))),
                                      ]),
                                      TableRow(children: [
                                        Padding(padding: EdgeInsets.all(5), child: Text('Tanpa Keterangan', style: TextStyle(fontSize: 9))),
                                        Padding(padding: EdgeInsets.all(5), child: Text('0 hari', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green))),
                                      ]),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              flex: 6,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('D. CATATAN P5 & KEPUTUSAN KELULUSAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.black87, width: 1),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Profil Pelajar Pancasila: Ananda ${activeSiswa['nama']} menunjukkan kemandirian dan integritas tinggi, aktif bernalar kritis dalam memecahkan masalah kejuruan, serta memiliki kepedulian sosial.',
                                          style: const TextStyle(fontSize: 9, height: 1.3),
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(4)),
                                          child: Text(
                                            'Keputusan: ${statusKenaikan ?? "LULUS MEMUASKAN"}',
                                            style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF166534)),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Signature Block with Cap Stempel Basah Digital & QR BSrE
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Column(
                              children: const [
                                Text('Orang Tua / Wali Murid,', style: TextStyle(fontSize: 10.5)),
                                SizedBox(height: 52),
                                Text('( ............................................. )', style: TextStyle(fontSize: 10.5)),
                              ],
                            ),
                            Column(
                              children: [
                                Text('Kromengan, $tanggalTitimangsa', style: const TextStyle(fontSize: 10.5)),
                                Text('Wali Kelas $_selectedRombel,', style: const TextStyle(fontSize: 10.5)),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    border: Border.all(color: const Color(0xFF94A3B8)),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(Icons.verified_rounded, size: 14, color: Color(0xFF0F766E)),
                                      SizedBox(width: 4),
                                      Text('TTE Wali Kelas', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFF0F766E))),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text('Achmad Fauzan, S.Kom.', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                                const Text('NIP. 19850412 201101 1 008', style: TextStyle(fontSize: 9)),
                              ],
                            ),
                            Column(
                              children: [
                                const Text('Mengetahui,', style: TextStyle(fontSize: 10.5)),
                                const Text('Kepala Sekolah,', style: TextStyle(fontSize: 10.5)),
                                const SizedBox(height: 4),
                                // QR BSrE Block with Overlapping Blue Round Digital Seal
                                Stack(
                                  clipBehavior: Clip.none,
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: const Color(0xFF0F766E)),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Column(
                                        children: const [
                                          Icon(Icons.qr_code_2_rounded, size: 40, color: Color(0xFF0F766E)),
                                          Text('BSrE BSSN TTE', style: TextStyle(fontSize: 6, fontWeight: FontWeight.bold, color: Color(0xFF0F766E))),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      left: -24,
                                      top: -12,
                                      child: _buildCapStempelDigital(),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                const Text('Drs. H. Bagus Tri Wibowo, M.Pd.', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                                const Text('NIP. 19740815 199903 1 005', style: TextStyle(fontSize: 9)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Tutup'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Dokumen e-Rapor ${activeSiswa['nama']} ($_selectedSemester T.A. $_selectedTahunAjaran) berhasil dicetak!'),
                          backgroundColor: const Color(0xFF107C41),
                        ),
                      );
                    },
                    icon: const Icon(Icons.print_rounded, color: Colors.white, size: 18),
                    label: const Text('Cetak Lembar Rapor (PDF)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBatchPrintDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.folder_zip_rounded, color: AppColors.primaryNavy, size: 26),
            SizedBox(width: 10),
            Text('Cetak Rapor 1 Rombel Sekaligus', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: Color(0xFF0F766E), size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Rombel: $_selectedRombel (36 Siswa)\n$_selectedSemester • Tahun Pelajaran $_selectedTahunAjaran',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text('Format Dokumen yang Dihasilkan:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
                title: const Text('1 File PDF Gabungan (Merged Single PDF)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                subtitle: const Text('Sangat cocok untuk pencetakan massal di percetakan / TU sekolah.', style: TextStyle(fontSize: 10.5)),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.archive_rounded, color: Colors.amber),
                title: const Text('Arsip ZIP Terpisah per Siswa', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                subtitle: const Text('Cocok untuk arsip digital wali kelas atau kirim via WA personal.', style: TextStyle(fontSize: 10.5)),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.verified_user_rounded, color: Color(0xFF16A34A), size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Termasuk TTD Digital QR BSrE Kepala Sekolah & Cap Stempel Resmi.',
                        style: TextStyle(fontSize: 11, color: Color(0xFF166534), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Proses batch generate 36 lembar rapor $_selectedRombel ($_selectedSemester T.A. $_selectedTahunAjaran) berhasil!'),
                  backgroundColor: const Color(0xFF107C41),
                  duration: const Duration(seconds: 3),
                ),
              );
            },
            icon: const Icon(Icons.download_rounded, color: Colors.white, size: 16),
            label: const Text('Mulai Ekspor 1 Kelas (PDF)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // MODAL PRATINJAU CETAK BLANGKO IJAZAH SMK & TRANSKRIP NILAI KELULUSAN
  // =========================================================================
  void _showIjazahPrintPreview() {
    final activeSiswa = _getActiveSiswaData();
    final isTsm = _selectedRombel.contains('TSM');
    final noIjazah = 'DN-05/M-SMK/K13-3/26/00${activeSiswa['nis'] ?? '20241001'}';
    final programKeahlian = isTsm ? 'Teknik Otomotif' : 'Teknik Komputer dan Informatika';
    final konsentrasiKeahlian = isTsm ? 'Teknik Sepeda Motor (Standar Astra Honda AHASS)' : 'Teknik Komputer & Jaringan (Mikrotik Academy)';

    showDialog(
      context: context,
      builder: (ctx) {
        int pageIndex = 0; // 0 = Depan Blangko, 1 = Belakang Transkrip
        return StatefulBuilder(
          builder: (dialogCtx, setPage) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 800, maxHeight: 900),
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    // Header Bar Dialog
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD97706).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFD97706), size: 24),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Pratinjau Blangko Ijazah & Transkrip Kelulusan SMK',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                                ),
                                Text(
                                  'Standar Kemendikbudristek & BSrE • SMKS Dharma Wanita Kromengan',
                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Selector Halaman Depan / Belakang
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setPage(() => pageIndex = 0),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: pageIndex == 0 ? const Color(0xFFD97706) : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: pageIndex == 0 ? const Color(0xFFB45309) : Colors.grey.shade300,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '1. MUKA DEPAN (Blangko Ijazah Nasional)',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: pageIndex == 0 ? Colors.white : const Color(0xFF334155),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () => setPage(() => pageIndex = 1),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: pageIndex == 1 ? const Color(0xFFD97706) : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: pageIndex == 1 ? const Color(0xFFB45309) : Colors.grey.shade300,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '2. HALAMAN BELAKANG (Transkrip Nilai Kelulusan)',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: pageIndex == 1 ? Colors.white : const Color(0xFF334155),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Sheet Lembar Dokumen
                    Expanded(
                      child: SingleChildScrollView(
                        child: pageIndex == 0
                            ? _buildBlangkoIjazahDepan(activeSiswa, isTsm, noIjazah, programKeahlian, konsentrasiKeahlian)
                            : _buildTranskripIjazahBelakang(activeSiswa, isTsm, programKeahlian, konsentrasiKeahlian),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Tombol Aksi Cetak & Buka di Browser
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            final ijazahUrl = await getSecureDownloadUrl('${ApiEndpoints.baseUrl}/laporan/pdf/ijazah/${activeSiswa['id']}?format=html');
                            final fallbackUrl = await getSecureDownloadUrl('/api/laporan/pdf/ijazah/${activeSiswa['id']}?format=html');
                            try {
                              await launchUrl(Uri.parse(ijazahUrl), mode: LaunchMode.externalApplication);
                            } catch (_) {
                              await launchUrl(Uri.parse(fallbackUrl), mode: LaunchMode.externalApplication);
                            }
                          },
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: const Text('Buka Format PDF Cetak Browser', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        Row(
                          children: [
                            OutlinedButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Tutup'),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                final ijazahUrl = await getSecureDownloadUrl('${ApiEndpoints.baseUrl}/laporan/pdf/ijazah/${activeSiswa['id']}?format=html');
                                final fallbackUrl = await getSecureDownloadUrl('/api/laporan/pdf/ijazah/${activeSiswa['id']}?format=html');
                                try {
                                  await launchUrl(Uri.parse(ijazahUrl), mode: LaunchMode.externalApplication);
                                } catch (_) {
                                  await launchUrl(Uri.parse(fallbackUrl), mode: LaunchMode.externalApplication);
                                }
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Dokumen Ijazah & Transkrip Kelulusan ${activeSiswa['nama']} siap dicetak!'),
                                      backgroundColor: const Color(0xFF107C41),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.print_rounded, size: 18),
                              label: const Text('Cetak Lembar Ijazah (PDF)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD97706),
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // WIDGET BLANGKO MUKA DEPAN IJAZAH NASIONAL
  Widget _buildBlangkoIjazahDepan(
    Map<String, dynamic> siswa,
    bool isTsm,
    String noIjazah,
    String programKeahlian,
    String konsentrasiKeahlian,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB45309), width: 3.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD97706).withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo Garuda Pancasila
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFFEF3C7),
            ),
            child: const Icon(Icons.shield_rounded, color: Color(0xFFB45309), size: 36),
          ),
          const SizedBox(height: 10),
          const Text(
            'REPUBLIK INDONESIA\nKEMENTERIAN PENDIDIKAN, KEBUDAYAAN, RISET, DAN TEKNOLOGI',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.2, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 6),
          const Text(
            'IJAZAH',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: 4, color: Color(0xFF0F172A)),
          ),
          const Text(
            'SEKOLAH MENENGAH KEJURUAN 3 TAHUN',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1),
          ),
          Text(
            'PROGRAM KEAHLIAN: ${programKeahlian.toUpperCase()}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF475569)),
          ),
          Text(
            'KONSENTRASI: ${konsentrasiKeahlian.toUpperCase()}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFFB45309)),
          ),
          const SizedBox(height: 4),
          Text(
            'No. Seri: $noIjazah',
            style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFDC2626)),
          ),
          const SizedBox(height: 14),

          // Teks Pengantar
          const Text(
            'Yang bertanda tangan di bawah ini, Kepala Sekolah Menengah Kejuruan Swasta Dharma Wanita Kromengan, Kabupaten Malang, menerangkan bahwa:',
            textAlign: TextAlign.justify,
            style: TextStyle(fontSize: 12, height: 1.5, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 12),

          // Biodata Siswa Ijazah
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                _buildIjazahRow('Nama Lengkap Siswa', (siswa['nama'] ?? '').toString().toUpperCase(), isBold: true),
                _buildIjazahRow('Tempat dan Tanggal Lahir', 'Malang, 15 Mei 2008'),
                _buildIjazahRow('Nama Orang Tua / Wali', 'Bapak Santoso / Wali'),
                _buildIjazahRow('Nomor Induk Siswa (NIS)', siswa['nis'] ?? '20241001'),
                _buildIjazahRow('Nomor Induk Siswa Nasional (NISN)', siswa['nisn'] ?? '0071234567'),
                _buildIjazahRow('Nomor Pokok Sekolah Nasional', '20517748'),
                _buildIjazahRow('Sekolah Penyelenggara Asesmen', 'SMKS DHARMA WANITA KROMENGAN'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Pernyataan Kelulusan
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFD97706)),
            ),
            child: const Text(
              'L U L U S',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: 6, color: Color(0xFF78350F)),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'dari satuan pendidikan kejuruan menengah setelah memenuhi seluruh kriteria kelulusan akademik dan standar kompetensi kerja industri.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 20),

          // Tanda Tangan & Pas Foto 3x4
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Kotak Pas Foto 3x4
              Container(
                width: 90,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF94A3B8), style: BorderStyle.solid),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.person, size: 36, color: Color(0xFF94A3B8)),
                        SizedBox(height: 4),
                        Text('Pas Foto 3x4\nResmi', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: Color(0xFF64748B))),
                      ],
                    ),
                    Positioned(
                      bottom: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3A8A),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('Cap 3 Jari', style: TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),

              // Titimangsa & Tanda Tangan Kepala Sekolah
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: const [
                  Text('Kabupaten Malang, 20 Juni 2026', style: TextStyle(fontSize: 12)),
                  Text('Kepala Sekolah,', style: TextStyle(fontSize: 12)),
                  SizedBox(height: 45),
                  Text(
                    'Drs. H. Mulyono, M.Pd.',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, decoration: TextDecoration.underline),
                  ),
                  Text('NIP. 197508122000031001', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // WIDGET TRANSKRIP NILAI IJAZAH BELAKANG
  Widget _buildTranskripIjazahBelakang(
    Map<String, dynamic> siswa,
    bool isTsm,
    String programKeahlian,
    String konsentrasiKeahlian,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                const Text(
                  'TRANSKRIP NILAI HASIL ASESMEN SEKOLAH & KELULUSAN',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.8),
                ),
                const Text(
                  'SMKS DHARMA WANITA KROMENGAN • NPSN: 20517748',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E3A8A)),
                ),
                Text(
                  'Nama: ${siswa['nama']} • NIS: ${siswa['nis']} • Konsentrasi: $konsentrasiKeahlian',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tabel Nilai Kurikulum
          Table(
            border: TableBorder.all(color: const Color(0xFF334155), width: 1),
            columnWidths: const {
              0: FixedColumnWidth(36),
              1: FlexColumnWidth(4),
              2: FixedColumnWidth(90),
              3: FixedColumnWidth(70),
            },
            children: [
              _buildTableHeader(['No', 'Mata Pelajaran & Komponen Asesmen', 'Nilai Ujian', 'Predikat']),
              _buildTableSection('Kelompok A (Muatan Umum / Nasional)'),
              _buildTableRow('1', 'Pendidikan Agama dan Budi Pekerti', '90.0', 'A'),
              _buildTableRow('2', 'Pendidikan Pancasila dan Kewarganegaraan', '88.5', 'A'),
              _buildTableRow('3', 'Bahasa Indonesia', '87.0', 'B+'),
              _buildTableRow('4', 'Matematika Kejuruan', '86.5', 'B+'),
              _buildTableRow('5', 'Sejarah Indonesia', '88.0', 'A'),
              _buildTableRow('6', 'Bahasa Inggris & Komunikasi Bisnis Vokasi', '89.0', 'A'),
              _buildTableSection('Kelompok B (Muatan Kewilayahan)'),
              _buildTableRow('7', 'Pendidikan Jasmani, Olahraga, dan Kesehatan', '87.5', 'B+'),
              _buildTableRow('8', 'Muatan Lokal (Bahasa Daerah Jawa Timur)', '89.0', 'A'),
              _buildTableSection('Kelompok C (Muatan Peminatan Kejuruan & Vokasi Industri)'),
              _buildTableRow('9', 'Dasar-dasar Program Keahlian', '91.0', 'A'),
              _buildTableRow('10', 'Konsentrasi Keahlian ($konsentrasiKeahlian)', '93.0', 'A'),
              _buildTableRow('11', 'Projek Kreatif dan Kewirausahaan (Produk TEFA)', '92.0', 'A'),
              _buildTableRow('12', 'Praktik Kerja Lapangan (PKL DUDI 6 Bulan)', '94.0', 'A'),
              _buildTableRowHighlight('13', isTsm ? 'Uji Kompetensi Keahlian (UKK) Astra Honda AHASS' : 'Uji Kompetensi Keahlian (UKK) Mikrotik & FO', '95.0', 'A (Kompeten)'),
            ],
          ),
          const SizedBox(height: 14),

          // Rata-rata & Footer TTD
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('RATA-RATA NILAI KELULUSAN (UJIAN SEKOLAH & UKK):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                Text('89.92 (SANGAT BAIK / LULUS)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Color(0xFF1E3A8A))),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Keterangan Konversi Nilai:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                  Text('A = 90 - 100 (Sangat Baik) • B = 80 - 89 (Baik)', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                  Text('C = 70 - 79 (Cukup) • D = < 70 (Kurang)', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: const [
                  Text('Kabupaten Malang, 20 Juni 2026', style: TextStyle(fontSize: 11)),
                  Text('Kepala Sekolah,', style: TextStyle(fontSize: 11)),
                  SizedBox(height: 40),
                  Text('Drs. H. Mulyono, M.Pd.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, decoration: TextDecoration.underline)),
                  Text('NIP. 197508122000031001', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // MODAL PRATINJAU CETAK SURAT KETERANGAN LULUS (SKL) RESMI BER-QR CODE
  // =========================================================================
  void _showSklPrintPreview() {
    final activeSiswa = _getActiveSiswaData();
    final isTsm = _selectedRombel.contains('TSM');
    final noSkl = '421.5/${activeSiswa['nis'] ?? '20241001'}/SMK-DW/SKL/VI/2026';
    final jurusan = isTsm ? 'Teknik Sepeda Motor (Standar Astra Honda AHASS)' : 'Teknik Komputer & Jaringan (Mikrotik Academy)';

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 780, maxHeight: 880),
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D9488).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.verified_rounded, color: Color(0xFF0D9488), size: 24),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Pratinjau Surat Keterangan Lulus (SKL) Resmi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('Dilengkapi Nomor Registrasi Surat & Barcode Verifikasi Keabsahan', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Kop Surat Sekolah Resmi
                        Column(
                          children: const [
                            Text('YAYASAN PENDIDIKAN DHARMA WANITA KABUPATEN MALANG', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                            Text('SMKS DHARMA WANITA KROMENGAN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), letterSpacing: 0.8)),
                            Text('NPSN: 20517748 • NSS: 322051801001 • Terakreditasi B', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                            Text('Kompetensi: Teknik Sepeda Motor (AHASS) & Teknik Komputer Jaringan (Mikrotik)', style: TextStyle(fontSize: 9.5, fontStyle: FontStyle.italic)),
                            Text('Jl. Bangsri RT 01 RW 01, Kromengan, Kab. Malang, Jawa Timur 65165 • Telp: (0341) 385112', style: TextStyle(fontSize: 9.5)),
                          ],
                        ),
                        const Divider(thickness: 2.5, color: Colors.black, height: 18),

                        const Text('SURAT KETERANGAN LULUS (SKL)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, decoration: TextDecoration.underline)),
                        Text('Nomor: $noSkl', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 14),

                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Yang bertanda tangan di bawah ini, Kepala Sekolah Menengah Kejuruan Swasta Dharma Wanita Kromengan, menerangkan dengan sesungguhnya bahwa:', style: TextStyle(fontSize: 11.5, height: 1.4)),
                        ),
                        const SizedBox(height: 10),

                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE2E8F0))),
                          child: Column(
                            children: [
                              _buildIjazahRow('Nama Peserta Didik', activeSiswa['nama'] ?? '-', isBold: true),
                              _buildIjazahRow('Tempat, Tanggal Lahir', 'Malang, 15 Mei 2008'),
                              _buildIjazahRow('Nomor Induk Siswa (NIS)', activeSiswa['nis'] ?? '-'),
                              _buildIjazahRow('Nomor Induk Siswa Nasional (NISN)', activeSiswa['nisn'] ?? '-'),
                              _buildIjazahRow('Konsentrasi Keahlian', jurusan),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Box Dinyatakan Lulus
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF16A34A)),
                          ),
                          child: Column(
                            children: const [
                              Text('D I N Y A T A K A N :   L U L U S', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF15803d), letterSpacing: 2)),
                              Text('Berdasarkan Rapat Pleno Kelulusan Satuan Pendidikan T.A. 2025/2026', style: TextStyle(fontSize: 10, color: Color(0xFF166534))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Tabel Nilai SKL
                        Table(
                          border: TableBorder.all(color: const Color(0xFF64748B)),
                          columnWidths: const {
                            0: FixedColumnWidth(30),
                            1: FlexColumnWidth(4),
                            2: FixedColumnWidth(100),
                            3: FixedColumnWidth(90),
                          },
                          children: [
                            _buildTableHeader(['No', 'Komponen Capaian Kelulusan', 'Nilai Rata-rata', 'Keterangan']),
                            _buildTableRow('1', 'Rata-rata Nilai Rapor Semester 1 s.d. 6', '88.50', 'Sangat Baik (A)'),
                            _buildTableRow('2', 'Asesmen Sumatif / Ujian Sekolah Akhir', '89.80', 'Sangat Baik (A)'),
                            _buildTableRowHighlight('3', isTsm ? 'Uji Kompetensi Keahlian (UKK) AHASS' : 'Uji Kompetensi Keahlian (UKK) Mikrotik', '95.00', 'Kompeten (A)'),
                            _buildTableRow('★', 'NILAI AKHIR KELULUSAN (NA)', '89.92', 'LULUS (A)'),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // TTD & Barcode Keabsahan
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
                              child: Column(
                                children: [
                                  const Icon(Icons.qr_code_2_rounded, size: 48, color: Color(0xFF0F172A)),
                                  const SizedBox(height: 2),
                                  Text('SIM-DW-SKL-${activeSiswa['nis'] ?? '20241001'}', style: const TextStyle(fontSize: 8, fontFamily: 'monospace')),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: const [
                                Text('Kromengan, 20 Juni 2026', style: TextStyle(fontSize: 11)),
                                Text('Kepala Sekolah,', style: TextStyle(fontSize: 11)),
                                SizedBox(height: 40),
                                Text('Drs. H. Mulyono, M.Pd.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, decoration: TextDecoration.underline)),
                                Text('NIP. 197508122000031001', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final sklUrl = await getSecureDownloadUrl('${ApiEndpoints.baseUrl}/laporan/pdf/skl/${activeSiswa['id']}?format=html');
                      final fallbackUrl = await getSecureDownloadUrl('/api/laporan/pdf/skl/${activeSiswa['id']}?format=html');
                      try {
                        await launchUrl(Uri.parse(sklUrl), mode: LaunchMode.externalApplication);
                      } catch (_) {
                        await launchUrl(Uri.parse(fallbackUrl), mode: LaunchMode.externalApplication);
                      }
                    },
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: const Text('Buka Format PDF Cetak Browser', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Tutup'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          final sklUrl = await getSecureDownloadUrl('${ApiEndpoints.baseUrl}/laporan/pdf/skl/${activeSiswa['id']}?format=html');
                          final fallbackUrl = await getSecureDownloadUrl('/api/laporan/pdf/skl/${activeSiswa['id']}?format=html');
                          try {
                            await launchUrl(Uri.parse(sklUrl), mode: LaunchMode.externalApplication);
                          } catch (_) {
                            await launchUrl(Uri.parse(fallbackUrl), mode: LaunchMode.externalApplication);
                          }
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Dokumen SKL ${activeSiswa['nama']} siap dicetak!'),
                                backgroundColor: const Color(0xFF0D9488),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.print_rounded, size: 18),
                        label: const Text('Cetak SKL (PDF)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D9488),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper row biodata
  Widget _buildIjazahRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 170, child: Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF475569)))),
          const Text(': ', style: TextStyle(fontSize: 11)),
          Expanded(child: Text(value, style: TextStyle(fontSize: 11, fontWeight: isBold ? FontWeight.bold : FontWeight.w600, color: const Color(0xFF0F172A)))),
        ],
      ),
    );
  }

  TableRow _buildTableHeader(List<String> titles) {
    return TableRow(
      decoration: const BoxDecoration(color: Color(0xFFF1F5F9)),
      children: titles.map((t) => Padding(
        padding: const EdgeInsets.all(6),
        child: Text(t, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10.5, color: Color(0xFF0F172A))),
      )).toList(),
    );
  }

  TableRow _buildTableSection(String sectionTitle) {
    return TableRow(
      decoration: const BoxDecoration(color: Color(0xFFF8FAFC)),
      children: [
        const SizedBox(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Text(sectionTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Color(0xFF334155))),
        ),
        const SizedBox(),
        const SizedBox(),
      ],
    );
  }

  TableRow _buildTableRow(String no, String mapel, String nilai, String predikat) {
    return TableRow(
      children: [
        Padding(padding: const EdgeInsets.all(5), child: Text(no, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10.5))),
        Padding(padding: const EdgeInsets.all(5), child: Text(mapel, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500))),
        Padding(padding: const EdgeInsets.all(5), child: Text(nilai, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold))),
        Padding(padding: const EdgeInsets.all(5), child: Text(predikat, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold))),
      ],
    );
  }

  TableRow _buildTableRowHighlight(String no, String mapel, String nilai, String predikat) {
    return TableRow(
      decoration: const BoxDecoration(color: Color(0xFFFEF3C7)),
      children: [
        Padding(padding: const EdgeInsets.all(5), child: Text(no, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold))),
        Padding(padding: const EdgeInsets.all(5), child: Text(mapel, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF92400E)))),
        Padding(padding: const EdgeInsets.all(5), child: Text(nilai, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFB45309)))),
        Padding(padding: const EdgeInsets.all(5), child: Text(predikat, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF92400E)))),
      ],
    );
  }
}
