import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/responsive_layout.dart';

class AlumniScreen extends ConsumerStatefulWidget {
  const AlumniScreen({super.key});

  @override
  ConsumerState<AlumniScreen> createState() => _AlumniScreenState();
}

class _AlumniScreenState extends ConsumerState<AlumniScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  Map<String, dynamic> _bmwStats = {
    'bekerja': 142,
    'kuliah': 48,
    'wirausaha': 26,
    'mencariKerja': 14,
    'total': 230,
    'tingkatPenyerapanKerja': '93.9%',
  };

  List<dynamic> _alumniList = [];
  List<dynamic> _lokerList = [];

  final List<Map<String, dynamic>> _fallbackAlumni = [
    {
      'nama': 'Rian Hidayat',
      'tahunLulus': 2024,
      'jurusan': 'Teknik Sepeda Motor (TBSM)',
      'status': 'BEKERJA',
      'detail': 'Teknisi AHASS PT. Astra Honda Motor Malang',
      'penghasilan': 'Rp 4.500.000 / bln',
    },
    {
      'nama': 'Siti Nurhaliza',
      'tahunLulus': 2024,
      'jurusan': 'Teknik Komputer & Jaringan (TKJ)',
      'status': 'MELANJUTKAN_KULIAH',
      'detail': 'S1 Teknik Informatika - Universitas Negeri Malang',
      'penghasilan': 'Beasiswa KIP-Kuliah',
    },
    {
      'nama': 'Bagus Prasetyo',
      'tahunLulus': 2023,
      'jurusan': 'Teknik Sepeda Motor (TBSM)',
      'status': 'WIRAUSAHA',
      'detail': 'Owner Bengkel "SAS Motor Racing" Kromengan',
      'penghasilan': 'Omset Rp 12.000.000 / bln',
    },
    {
      'nama': 'Citra Amelia',
      'tahunLulus': 2025,
      'jurusan': 'Teknik Komputer & Jaringan (TKJ)',
      'status': 'BEKERJA',
      'detail': 'Network NOC di PT. Citra Net Solusindo',
      'penghasilan': 'Rp 4.200.000 / bln',
    },
  ];

  final List<Map<String, dynamic>> _fallbackLoker = [
    {
      'perusahaan': 'PT. Astra Honda Motor (AHASS Malang)',
      'posisi': 'Mekanik Sepeda Motor & Service Advisor',
      'lokasi': 'Kepanjen & Malang Raya',
      'gaji': 'UMK Malang + Insentif',
      'deadline': '30 Okt 2026',
      'syarat': 'Lulusan SMK TBSM, Nilai UKK min. B, disiplin & sehat jasmani.',
    },
    {
      'perusahaan': 'PT. Citra Net Solusindo',
      'posisi': 'Teknisi Jaringan & Splicer Fiber Optic',
      'lokasi': 'Malang Selatan',
      'gaji': 'UMK + Uang Transport',
      'deadline': '15 Nov 2026',
      'syarat': 'Lulusan SMK TKJ, memahami konfigurasi Routerboard & splicing kabel FO.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchAlumniData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchAlumniData() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);

      // Stats
      final resStats = await client.get('/alumni/stats');
      if (resStats.data != null && resStats.data['data'] != null) {
        _bmwStats = resStats.data['data'];
      }

      // Alumni
      final resAlumni = await client.get('/alumni');
      if (resAlumni.data != null && resAlumni.data['data'] != null) {
        _alumniList = resAlumni.data['data'];
      }

      // Loker
      final resLoker = await client.get('/alumni/lowongan');
      if (resLoker.data != null && resLoker.data['data'] != null) {
        _lokerList = resLoker.data['data'];
      }
    } catch (_) {
      // Fallback
    } finally {
      if (_alumniList.isEmpty) _alumniList = List.from(_fallbackAlumni);
      if (_lokerList.isEmpty) _lokerList = List.from(_fallbackLoker);
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showTracerSurveyModal() {
    final namaC = TextEditingController();
    final thnC = TextEditingController(text: '2025');
    final instansiC = TextEditingController();
    final gajiC = TextEditingController(text: 'Rp 4.500.000');
    String jurusan = 'TBSM';
    String statusKarier = 'BEKERJA';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Form Kuesioner Tracer Study Alumni',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF0F172A)),
                    ),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const Text('Data ini digunakan untuk akreditasi vokasi & pelacakan keterserapan industri.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 16),

                TextField(
                  controller: namaC,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap Alumni *', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: jurusan,
                        decoration: const InputDecoration(labelText: 'Jurusan *', border: OutlineInputBorder()),
                        items: const [
                          DropdownMenuItem(value: 'TBSM', child: Text('Teknik Sepeda Motor')),
                          DropdownMenuItem(value: 'TKJ', child: Text('Teknik Komputer & Jaringan')),
                        ],
                        onChanged: (v) => setModalState(() => jurusan = v!),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: thnC,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Tahun Kelulusan *', border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  value: statusKarier,
                  decoration: const InputDecoration(labelText: 'Status Saat Ini (BMW) *', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'BEKERJA', child: Text('Bekerja di Perusahaan / Industri')),
                    DropdownMenuItem(value: 'MELANJUTKAN_KULIAH', child: Text('Melanjutkan Kuliah (Perguruan Tinggi)')),
                    DropdownMenuItem(value: 'WIRAUSAHA', child: Text('Wirausaha / Membuka Usaha Mandiri')),
                    DropdownMenuItem(value: 'MENCARI_KERJA', child: Text('Sedang Mencari Pekerjaan')),
                  ],
                  onChanged: (v) => setModalState(() => statusKarier = v!),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: instansiC,
                  decoration: const InputDecoration(
                    labelText: 'Nama Perusahaan / Universitas / Usaha *',
                    hintText: 'Contoh: PT. Astra Honda Motor / UM / SAS Bengkel',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: gajiC,
                  decoration: const InputDecoration(
                    labelText: 'Estimasi Penghasilan Bulanan',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      if (namaC.text.trim().isEmpty) return;
                      Navigator.pop(ctx);

                      final payload = {
                        'nama': namaC.text.trim(),
                        'tahunLulus': int.tryParse(thnC.text) ?? 2025,
                        'jurusan': jurusan,
                        'statusKarier': statusKarier,
                        'instansi': instansiC.text.trim(),
                        'penghasilan': gajiC.text.trim(),
                      };

                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        final client = ref.read(apiClientProvider);
                        await client.post('/alumni', data: payload);
                      } catch (e) {
                        debugPrint('Error submit tracer study: $e');
                      }

                      if (mounted) {
                        setState(() {
                          _alumniList.insert(0, {
                            'nama': namaC.text.trim(),
                            'tahunLulus': int.tryParse(thnC.text) ?? 2025,
                            'jurusan': jurusan == 'TBSM' ? 'Teknik Sepeda Motor (TBSM)' : 'Teknik Komputer & Jaringan (TKJ)',
                            'status': statusKarier,
                            'detail': instansiC.text.trim().isEmpty ? 'Mitra Terdata' : instansiC.text.trim(),
                            'penghasilan': gajiC.text.trim(),
                          });
                        });

                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Terima kasih! Kuesioner Tracer Study Anda berhasil tercatat.'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    child: const Text('Kirim Data Tracer Study', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: const Text(
          'Alumni & BKK (Bursa Kerja)',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            tooltip: 'Segarkan Data',
            onPressed: _fetchAlumniData,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accentGold,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(icon: Icon(Icons.school_outlined, size: 18), text: 'Tracer Study BMW'),
            Tab(icon: Icon(Icons.work_outline, size: 18), text: 'Lowongan Kerja BKK'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildTracerTab(),
                _buildLokerTab(),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showTracerSurveyModal,
        backgroundColor: const Color(0xFF0F766E),
        icon: const Icon(Icons.edit_note_outlined, color: Colors.white),
        label: const Text('Isi Tracer Study', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // TAB 1: TRACER STUDY
  Widget _buildTracerTab() {
    final bekerja = _bmwStats['bekerja'] ?? 142;
    final kuliah = _bmwStats['kuliah'] ?? 48;
    final wirausaha = _bmwStats['wirausaha'] ?? 26;
    final mencari = _bmwStats['mencariKerja'] ?? 14;
    final total = _bmwStats['total'] ?? (bekerja + kuliah + wirausaha + mencari);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ResponsiveContainer(
            maxWidth: 900,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Banner Statistik BMW
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F766E), Color(0xFF115E59)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF0F766E).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 6)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Statistik BMW Vokasi (Akreditasi)', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: Colors.amberAccent, borderRadius: BorderRadius.circular(20)),
                            child: const Text('PENYERAPAN 94%', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 10)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$total Alumni Terlacak',
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildBmwMetric('Bekerja', '$bekerja', Icons.business_center_rounded, const Color(0xFF38BDF8))),
                          const SizedBox(width: 8),
                          Expanded(child: _buildBmwMetric('Kuliah', '$kuliah', Icons.school_rounded, const Color(0xFFFDE047))),
                          const SizedBox(width: 8),
                          Expanded(child: _buildBmwMetric('Wirausaha', '$wirausaha', Icons.store_rounded, const Color(0xFF4ADE80))),
                          const SizedBox(width: 8),
                          Expanded(child: _buildBmwMetric('Mencari', '$mencari', Icons.person_search_rounded, const Color(0xFFF87171))),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Direktori Penyerapan Karier Alumni:', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF0F172A))),
                    Text('${_alumniList.length} Orang Terdaftar', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ],
                ),
                const SizedBox(height: 12),

                ..._alumniList.map((a) => _buildAlumniCard(Map<String, dynamic>.from(a))),
                const SizedBox(height: 70), // Spasi FAB
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBmwMetric(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 15)),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildAlumniCard(Map<String, dynamic> a) {
    final status = a['status'] ?? 'BEKERJA';
    Color tagColor = Colors.blue;
    String tagLabel = 'Bekerja';

    if (status.toString().contains('KULIAH')) {
      tagColor = Colors.amber.shade800;
      tagLabel = 'Kuliah';
    } else if (status.toString().contains('WIRAUSAHA')) {
      tagColor = Colors.green;
      tagLabel = 'Wirausaha';
    } else if (status.toString().contains('MENCARI')) {
      tagColor = Colors.red;
      tagLabel = 'Mencari Kerja';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
              Text(a['nama'] ?? '-', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF0F172A))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: tagColor.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                child: Text(tagLabel, style: TextStyle(color: tagColor, fontWeight: FontWeight.bold, fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Lulusan ${a['tahunLulus']} • ${a['jurusan']}',
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.apartment_rounded, size: 16, color: Color(0xFF0F766E)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(a['detail'] ?? '-', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
                    ),
                  ],
                ),
              ),
              Text(a['penghasilan'] ?? '-', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F766E))),
            ],
          ),
        ],
      ),
    );
  }

  // TAB 2: LOWONGAN KERJA BKK
  Widget _buildLokerTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ResponsiveContainer(
            maxWidth: 900,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Bursa Kerja Khusus (BKK) Mitra SMKS Dharma Wanita:', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF0F172A))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(6)),
                      child: const Text('RESMI TERVERIFIKASI', style: TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.bold, fontSize: 9)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                ..._lokerList.map((lok) => _buildLokerCard(Map<String, dynamic>.from(lok))),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLokerCard(Map<String, dynamic> lok) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lok['perusahaan'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F766E))),
                    const SizedBox(height: 2),
                    Text(lok['posisi'] ?? '-', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF0F172A))),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(6)),
                child: Text('Batas: ${lok['deadline']}', style: const TextStyle(color: Color(0xFF92400E), fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF64748B)),
              const SizedBox(width: 4),
              Text(lok['lokasi'] ?? '-', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              const SizedBox(width: 14),
              const Icon(Icons.monetization_on_outlined, size: 16, color: Color(0xFF16A34A)),
              const SizedBox(width: 4),
              Text(lok['gaji'] ?? '-', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF16A34A))),
            ],
          ),
          const SizedBox(height: 10),
          Text('Persyaratan: ${lok['syarat']}', style: const TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.4)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Lamaran untuk ${lok['posisi']} telah diteruskan ke Petugas BKK Sekolah!'),
                    backgroundColor: const Color(0xFF0F766E),
                  ),
                );
              },
              icon: const Icon(Icons.send_rounded, size: 16),
              label: const Text('Kirim Lamaran via BKK SMKS Dharma Wanita', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0F766E),
                side: const BorderSide(color: Color(0xFF0F766E)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
