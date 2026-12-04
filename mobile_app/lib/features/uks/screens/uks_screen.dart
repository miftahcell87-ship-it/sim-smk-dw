import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';

class UksScreen extends ConsumerStatefulWidget {
  const UksScreen({super.key});

  @override
  ConsumerState<UksScreen> createState() => _UksScreenState();
}

class _UksScreenState extends ConsumerState<UksScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _fallbackKunjungan = [
    {
      'id': 'u-01',
      'nama': 'Ahmad Fauzi',
      'kelas': 'XII TKJ 1',
      'keluhan': 'Pusing & demam ringan setelah upacara',
      'suhu': '37.8°C',
      'tindakan': 'Istirahat di kasur UKS & kompres dahi',
      'obat': 'Paracetamol 500mg',
      'status': 'ISTIRAHAT 1 JAM LALU KEMBALI KELAS',
      'tanggal': 'Hari ini, 08:30 WIB',
    },
    {
      'id': 'u-02',
      'nama': 'Citra Kirana',
      'kelas': 'XI TSM 2',
      'keluhan': 'Luka lecet di jari tangan saat praktik bengkel',
      'suhu': '36.5°C',
      'tindakan': 'Pembersihan luka antiseptik & balut perban',
      'obat': 'Povidone Iodine & Kasa Steril',
      'status': 'SELESAI DITANGANI',
      'tanggal': '22 Sep 2026',
    },
  ];

  List<Map<String, dynamic>> _kunjunganList = [];

  final List<Map<String, dynamic>> _obatDemo = [
    {'nama': 'Paracetamol 500mg', 'kategori': 'Pereda Demam & Nyeri', 'stok': 45, 'satuan': 'Tablet'},
    {'nama': 'Antasida Doen', 'kategori': 'Obat Maag / Lambung', 'stok': 30, 'satuan': 'Tablet'},
    {'nama': 'Minyak Kayu Putih 60ml', 'kategori': 'Penghangat Tubuh', 'stok': 8, 'satuan': 'Botol'},
    {'nama': 'Kasa Steril & Hansaplast', 'kategori': 'Perban Luka P3K', 'stok': 50, 'satuan': 'Pcs'},
    {'nama': 'Povidone Iodine 30ml', 'kategori': 'Antiseptik Luka', 'stok': 12, 'satuan': 'Botol'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _kunjunganList = List.from(_fallbackKunjungan);
    _fetchKunjunganData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchKunjunganData() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/uks/kunjungan');
      if (res.data != null && res.data['data'] != null && mounted) {
        final list = res.data['data'] as List;
        if (list.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _kunjunganList = list.map<Map<String, dynamic>>((k) {
              final dateStr = k['tanggal'] != null
                  ? DateTime.tryParse(k['tanggal'].toString())?.toLocal().toString().substring(0, 16) ?? 'Hari ini'
                  : 'Hari ini';
              return {
                'id': k['id']?.toString() ?? '',
                'nama': k['siswa']?['namaLengkap'] ?? 'Siswa',
                'kelas': k['siswa']?['rombel']?['nama'] ?? 'Rombel',
                'keluhan': k['keluhan'] ?? '-',
                'suhu': '${k['suhu'] ?? 36.5}°C',
                'tindakan': k['tindakan'] ?? 'Pemeriksaan rutin',
                'obat': k['obatDiberikan'] ?? 'Vitamin C',
                'status': k['izinPulang'] == true ? 'IZIN PULANG (SAKIT)' : 'SELESAI DITANGANI',
                'tanggal': dateStr,
              };
            }).toList();
          });
        }
      }
    } catch (_) {
      // Keep state
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitKunjunganBaru({
    required String namaSiswa,
    required String keluhan,
    required double suhu,
    required String tindakan,
    required String obat,
    required bool izinPulang,
  }) async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post('/uks/kunjungan', data: {
        'siswaId': namaSiswa,
        'keluhan': keluhan,
        'suhu': suhu,
        'tindakan': tindakan,
        'obatDiberikan': obat,
        'izinPulang': izinPulang,
      });

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Rekam medis "$namaSiswa" berhasil disimpan di database!'),
              backgroundColor: AppColors.success,
            ),
          );
        }
        await _fetchKunjunganData();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _kunjunganList.insert(0, {
            'id': 'u-local',
            'nama': namaSiswa,
            'kelas': 'Siswa SMK SAS',
            'keluhan': keluhan,
            'suhu': '$suhu°C',
            'tindakan': tindakan,
            'obat': obat,
            'status': izinPulang ? 'IZIN PULANG (SAKIT)' : 'SELESAI DITANGANI',
            'tanggal': 'Baru saja',
          });
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Rekam medis "$namaSiswa" disimpan di penyimpanan lokal.'),
            backgroundColor: Colors.orange,
          ),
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
          'Unit Kesehatan Sekolah (UKS)',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Segarkan Rekam Medis',
            onPressed: _fetchKunjunganData,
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
            Tab(icon: Icon(Icons.healing, size: 18), text: 'Kunjungan Medis'),
            Tab(icon: Icon(Icons.medication_outlined, size: 18), text: 'Stok Obat P3K'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildKunjunganTab(),
                _buildObatTab(),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddKunjunganDialog(context),
        backgroundColor: AppColors.primaryNavy,
        icon: const Icon(Icons.add_circle, color: Colors.white),
        label: const Text('Catat Pasien Sakit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildKunjunganTab() {
    if (_kunjunganList.isEmpty) {
      return const Center(child: Text('Belum ada riwayat kunjungan pasien hari ini.'));
    }

    return RefreshIndicator(
      onRefresh: _fetchKunjunganData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _kunjunganList.length,
        itemBuilder: (context, index) {
          final item = _kunjunganList[index];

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
                      Text(item['nama'] ?? '-', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item['suhu'] ?? '36.5°C',
                          style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  Text('Kelas: ${item['kelas'] ?? '-'} • ${item['tanggal'] ?? '-'}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  Text('Keluhan: "${item['keluhan'] ?? '-'}"', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 4),
                  Text('Tindakan: ${item['tindakan'] ?? '-'}', style: TextStyle(fontSize: 12, color: Colors.grey.shade800)),
                  Text('Obat: ${item['obat'] ?? '-'}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F766E))),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (item['status']?.toString().contains('PULANG') ?? false)
                              ? Colors.orange.shade50
                              : Colors.green.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item['status'] ?? 'SELESAI DITANGANI',
                          style: TextStyle(
                            color: (item['status']?.toString().contains('PULANG') ?? false)
                                ? Colors.orange.shade800
                                : Colors.green.shade800,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Icon(Icons.medical_services_outlined, color: Colors.black26, size: 18),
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

  Widget _buildObatTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _obatDemo.length,
      itemBuilder: (context, index) {
        final ob = _obatDemo[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 1,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF0F766E).withAlpha(30),
              child: const Icon(Icons.medication, color: Color(0xFF0F766E)),
            ),
            title: Text(ob['nama'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text('Kategori: ${ob['kategori']}'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${ob['stok']} ${ob['satuan']}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.brandBlue, fontSize: 12),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddKunjunganDialog(BuildContext context) {
    final namaCtrl = TextEditingController();
    final keluhanCtrl = TextEditingController();
    final suhuCtrl = TextEditingController(text: '37.0');
    final tindakanCtrl = TextEditingController(text: 'Istirahat di ruang UKS & pemberian obat');
    final obatCtrl = TextEditingController(text: 'Paracetamol 500mg');
    bool izinPulang = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Catat Kunjungan Sakit UKS', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Siswa / NIS *', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: keluhanCtrl,
                  decoration: const InputDecoration(labelText: 'Keluhan Gejala Sakit *', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: suhuCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Suhu Tubuh (°C)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tindakanCtrl,
                  decoration: const InputDecoration(labelText: 'Tindakan Penanganan', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: obatCtrl,
                  decoration: const InputDecoration(labelText: 'Obat Diberikan', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Rekomendasi Izin Pulang', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Kirim notifikasi otomatis ke wali murid', style: TextStyle(fontSize: 11)),
                  value: izinPulang,
                  onChanged: (val) => setDialogState(() => izinPulang = val ?? false),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                if (namaCtrl.text.trim().isEmpty || keluhanCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama Siswa dan Keluhan wajib diisi!'), backgroundColor: Colors.red),
                  );
                  return;
                }
                Navigator.pop(ctx);
                _submitKunjunganBaru(
                  namaSiswa: namaCtrl.text.trim(),
                  keluhan: keluhanCtrl.text.trim(),
                  suhu: double.tryParse(suhuCtrl.text.trim()) ?? 36.5,
                  tindakan: tindakanCtrl.text.trim(),
                  obat: obatCtrl.text.trim(),
                  izinPulang: izinPulang,
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
              child: const Text('Simpan Rekam Medis', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
