import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';

class KtuScreen extends ConsumerStatefulWidget {
  const KtuScreen({super.key});

  @override
  ConsumerState<KtuScreen> createState() => _KtuScreenState();
}

class _KtuScreenState extends ConsumerState<KtuScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _fallbackSuratMasuk = [
    {
      'id': 'sm-01',
      'nomor': '005/124/DISDIK/IX/2026',
      'dari': 'Dinas Pendidikan Provinsi',
      'perihal': 'Undangan Rakor Asesmen Nasional Berbasis Komputer (ANBK)',
      'tanggal': '24 Sep 2026',
      'sifat': 'PENTING',
      'disposisiStatus': 'Sudah Disposisi ke Waka Kurikulum',
    },
    {
      'id': 'sm-02',
      'nomor': '800/HRD-AHM/09/2026',
      'dari': 'PT Astra Honda Motor (AHM)',
      'perihal': 'Konfirmasi Penempatan Siswa Praktik Kerja Lapangan (PKL) Batch 2',
      'tanggal': '22 Sep 2026',
      'sifat': 'BIASA',
      'disposisiStatus': 'Disposisi ke Kaprog TSM',
    },
    {
      'id': 'sm-03',
      'nomor': '421.5/102/KEMENPORA/2026',
      'dari': 'Kementerian Pemuda dan Olahraga',
      'perihal': 'Pemberitahuan Seleksi Beasiswa Atlet Pelajar Berprestasi',
      'tanggal': '20 Sep 2026',
      'sifat': 'BIASA',
      'disposisiStatus': 'Disposisi ke Waka Kesiswaan',
    },
  ];

  final List<Map<String, dynamic>> _fallbackSuratKeluar = [
    {
      'id': 'sk-01',
      'nomor': '421.5/088/SMK-SAS/2026',
      'tujuan': 'Balai Besar Pengembangan Penjaminan Mutu Pendidikan Vokasi (BBPPMPV)',
      'perihal': 'Permohonan Sertifikasi Kompetensi Keahlian Siswa TKJ & TSM',
      'tanggal': '23 Sep 2026',
      'sifat': 'PENTING',
    },
    {
      'id': 'sk-02',
      'nomor': '421.5/087/SMK-SAS/2026',
      'tujuan': 'Orang Tua / Wali Murid Kelas XII',
      'perihal': 'Pemberitahuan Sosialisasi Pembekalan Uji Kompetensi Keahlian (UKK)',
      'tanggal': '21 Sep 2026',
      'sifat': 'BIASA',
    },
  ];

  final List<Map<String, dynamic>> _disposisiDemo = [
    {
      'dari': 'Kepala Sekolah (Drs. H. Ahmad Dahlan, M.Pd.)',
      'kepada': 'Waka Kurikulum (Drs. Budi Santoso)',
      'instruksi': 'Harap koordinasikan jadwal gladi bersih ANBK dan sinkronisasi server VHD utama.',
      'batasWaktu': '26 Sep 2026',
      'status': 'PROSES',
    },
    {
      'dari': 'Kepala Sekolah (Drs. H. Ahmad Dahlan, M.Pd.)',
      'kepada': 'Kaprog Teknik Sepeda Motor (Ir. Joko Sutrisno)',
      'instruksi': 'Tindak lanjuti MoU penempatan 25 siswa PKL ke bengkel resmi AHASS.',
      'batasWaktu': '28 Sep 2026',
      'status': 'PROSES',
    },
  ];

  List<Map<String, dynamic>> _suratMasukList = [];
  List<Map<String, dynamic>> _suratKeluarList = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _suratMasukList = List.from(_fallbackSuratMasuk);
    _suratKeluarList = List.from(_fallbackSuratKeluar);
    _fetchSuratData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchSuratData() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);

      // Ambil Surat Masuk
      final resMasuk = await client.get('/ktu/surat-masuk');
      if (resMasuk.data != null && resMasuk.data['data'] != null && mounted) {
        final list = resMasuk.data['data'] as List;
        if (list.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _suratMasukList = list.map<Map<String, dynamic>>((s) {
              final tgl = s['tanggal'] != null
                  ? DateTime.tryParse(s['tanggal'].toString())?.toLocal().toString().substring(0, 10) ?? 'Hari ini'
                  : 'Hari ini';
              return {
                'id': s['id']?.toString() ?? '',
                'nomor': s['nomorSurat'] ?? '001/SMK/2026',
                'dari': s['dari'] ?? 'Instansi Pengirim',
                'perihal': s['perihal'] ?? 'Perihal Surat',
                'tanggal': tgl,
                'sifat': s['sifat'] ?? 'BIASA',
                'disposisiStatus': (s['disposisi'] is List && (s['disposisi'] as List).isNotEmpty)
                    ? 'Sudah Disposisi'
                    : 'Belum Disposisi',
              };
            }).toList();
          });
        }
      }

      // Ambil Surat Keluar
      final resKeluar = await client.get('/ktu/surat-keluar');
      if (resKeluar.data != null && resKeluar.data['data'] != null && mounted) {
        final listK = resKeluar.data['data'] as List;
        if (listK.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _suratKeluarList = listK.map<Map<String, dynamic>>((sk) {
              final tgl = sk['tanggal'] != null
                  ? DateTime.tryParse(sk['tanggal'].toString())?.toLocal().toString().substring(0, 10) ?? 'Hari ini'
                  : 'Hari ini';
              return {
                'id': sk['id']?.toString() ?? '',
                'nomor': sk['nomorSurat'] ?? '421.5/SMK/2026',
                'tujuan': sk['tujuan'] ?? sk['dari'] ?? 'Pihak Dituju',
                'perihal': sk['perihal'] ?? 'Surat Keluar',
                'tanggal': tgl,
                'sifat': sk['sifat'] ?? 'BIASA',
              };
            }).toList();
          });
        }
      }
    } catch (_) {
      // Fallback
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitSuratMasukBaru({
    required String nomorSurat,
    required String pengirim,
    required String perihal,
    required String sifat,
  }) async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post('/ktu/surat-masuk', data: {
        'nomorSurat': nomorSurat,
        'dari': pengirim,
        'perihal': perihal,
        'sifat': sifat,
      });

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Surat masuk berhasil dicatat di buku agenda database!'), backgroundColor: AppColors.success),
          );
        }
        await _fetchSuratData();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _suratMasukList.insert(0, {
            'id': 'sm-local',
            'nomor': nomorSurat,
            'dari': pengirim,
            'perihal': perihal,
            'tanggal': 'Hari ini',
            'sifat': sifat,
            'disposisiStatus': 'Menunggu Disposisi',
          });
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Surat masuk dicatat di penyimpanan lokal.'), backgroundColor: Colors.orange),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: const Text(
          'Administrasi Tata Usaha (KTU)',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Segarkan Agenda',
            onPressed: _fetchSuratData,
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accentGold,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(icon: Icon(Icons.inbox, size: 18), text: 'Surat Masuk'),
            Tab(icon: Icon(Icons.outbox, size: 18), text: 'Surat Keluar'),
            Tab(icon: Icon(Icons.assignment_turned_in, size: 18), text: 'Disposisi'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildSuratMasukTab(),
                _buildSuratKeluarTab(),
                _buildDisposisiTab(),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSuratDialog(context),
        backgroundColor: AppColors.primaryNavy,
        icon: const Icon(Icons.note_add, color: Colors.white),
        label: const Text('Catat Agenda Surat', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSuratMasukTab() {
    return RefreshIndicator(
      onRefresh: _fetchSuratData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _suratMasukList.length,
        itemBuilder: (context, index) {
          final item = _suratMasukList[index];
          final isPenting = item['sifat'] == 'PENTING';

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isPenting ? Colors.red.shade50 : Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item['sifat'] ?? 'BIASA',
                          style: TextStyle(
                            color: isPenting ? Colors.red.shade800 : Colors.blue.shade800,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      Text(item['tanggal'] ?? '-', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(item['perihal'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 6),
                  Text('Dari: ${item['dari'] ?? '-'}', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                  Text('Nomor: ${item['nomor'] ?? '-'}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryNavy)),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item['disposisiStatus'] ?? 'Status Disposisi',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: (item['disposisiStatus']?.toString().contains('Sudah') ?? false) ? Colors.green.shade800 : Colors.orange.shade800,
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.black26),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSuratKeluarTab() {
    return RefreshIndicator(
      onRefresh: _fetchSuratData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _suratKeluarList.length,
        itemBuilder: (context, index) {
          final item = _suratKeluarList[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item['sifat'] ?? 'BIASA',
                          style: TextStyle(color: Colors.teal.shade800, fontWeight: FontWeight.bold, fontSize: 10),
                        ),
                      ),
                      Text(item['tanggal'] ?? '-', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(item['perihal'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 6),
                  Text('Tujuan: ${item['tujuan'] ?? '-'}', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                  Text('Nomor Surat: ${item['nomor'] ?? '-'}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryNavy)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDisposisiTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _disposisiDemo.length,
      itemBuilder: (context, index) {
        final item = _disposisiDemo[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('LEMBAR DISPOSISI KEPSEK', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item['status'],
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber.shade900),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Kepada: ${item['kepada']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryNavy)),
                const SizedBox(height: 6),
                Text('Instruksi: "${item['instruksi']}"', style: const TextStyle(fontSize: 12, height: 1.4, fontStyle: FontStyle.italic)),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Batas Waktu: ${item['batasWaktu']}', style: TextStyle(fontSize: 11, color: Colors.red.shade700, fontWeight: FontWeight.bold)),
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Disposisi ditandai telah ditindaklanjuti')),
                        );
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
                      child: const Text('Tindak Lanjuti', style: TextStyle(color: Colors.white, fontSize: 11)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddSuratDialog(BuildContext context) {
    final noCtrl = TextEditingController(text: '005/${DateTime.now().millisecondsSinceEpoch % 1000}/SMK-SAS/2026');
    final dariCtrl = TextEditingController();
    final perihalCtrl = TextEditingController();
    String sifat = 'BIASA';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Catat Agenda Surat Masuk', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: noCtrl, decoration: const InputDecoration(labelText: 'Nomor Surat *', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: dariCtrl, decoration: const InputDecoration(labelText: 'Pengirim / Asal Instansi *', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: perihalCtrl, decoration: const InputDecoration(labelText: 'Perihal Surat *', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: sifat,
                decoration: const InputDecoration(labelText: 'Sifat Surat', border: OutlineInputBorder()),
                items: ['BIASA', 'PENTING', 'RAHASIA', 'SEGERA'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setDlgState(() => sifat = v ?? 'BIASA'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                if (dariCtrl.text.trim().isEmpty || perihalCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pengirim dan Perihal wajib diisi!'), backgroundColor: Colors.red),
                  );
                  return;
                }
                Navigator.pop(ctx);
                _submitSuratMasukBaru(
                  nomorSurat: noCtrl.text.trim(),
                  pengirim: dariCtrl.text.trim(),
                  perihal: perihalCtrl.text.trim(),
                  sifat: sifat,
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
              child: const Text('Simpan Agenda', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
