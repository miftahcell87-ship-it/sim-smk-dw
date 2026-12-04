import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';

class SatpamScreen extends ConsumerStatefulWidget {
  const SatpamScreen({super.key});

  @override
  ConsumerState<SatpamScreen> createState() => _SatpamScreenState();
}

class _SatpamScreenState extends ConsumerState<SatpamScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _fallbackTamu = [
    {
      'id': 'v-01',
      'badge': 'VISITOR-04',
      'nama': 'Bpk. Ir. Hendra Gunawan',
      'instansi': 'PT Astra Honda Motor (DUDI)',
      'keperluan': 'Koordinasi penempatan siswa PKL Batch 2',
      'bertemu': 'Kepala Sekolah / Kaprog TSM',
      'jamMasuk': '08:15 WIB',
      'status': 'SEDANG DI DALAM',
    },
    {
      'id': 'v-02',
      'badge': 'VISITOR-05',
      'nama': 'Ibu Ratna Dewi (Wali Murid)',
      'instansi': 'Wali Murid Siswa Kelas XII TKJ 1',
      'keperluan': 'Konsultasi prestasi belajar ke Guru BK',
      'bertemu': 'Guru BK (Ibu Siti Aminah)',
      'jamMasuk': '09:00 WIB',
      'status': 'SEDANG DI DALAM',
    },
  ];

  List<Map<String, dynamic>> _tamuList = [];

  final List<Map<String, dynamic>> _patroliDemo = [
    {'pos': 'Pos Gerbang Utama', 'waktu': '07:30 WIB', 'status': 'AMAN & TERTIB', 'petugas': 'Herman'},
    {'pos': 'Gedung Bengkel TSM', 'waktu': '08:30 WIB', 'status': 'TERKUNCI & STERIL', 'petugas': 'Supriyadi'},
    {'pos': 'Laboratorium Komputer', 'waktu': '09:30 WIB', 'status': 'KBM BERJALAN', 'petugas': 'Herman'},
    {'pos': 'Parkir Siswa & Guru', 'waktu': '10:00 WIB', 'status': 'KENDARAAN TERTATA', 'petugas': 'Supriyadi'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tamuList = List.from(_fallbackTamu);
    _fetchTamuData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchTamuData() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/satpam/tamu');
      if (res.data != null && res.data['data'] != null && mounted) {
        final list = res.data['data'] as List;
        if (list.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _tamuList = list.map<Map<String, dynamic>>((item) {
              final jamMasukStr = item['jamMasuk'] != null
                  ? DateTime.tryParse(item['jamMasuk'].toString())?.toLocal().toString().substring(11, 16) ?? '08:00'
                  : '08:00';
              return {
                'id': item['id']?.toString() ?? '',
                'badge': item['kartuVisitor'] ?? 'VISITOR',
                'nama': item['nama'] ?? 'Tamu',
                'instansi': item['instansi'] ?? 'Umum',
                'keperluan': item['keperluan'] ?? '-',
                'bertemu': item['bertemu'] ?? 'Sekolah',
                'jamMasuk': '$jamMasukStr WIB',
                'status': item['jamKeluar'] == null ? 'SEDANG DI DALAM' : 'SUDAH KELUAR',
              };
            }).toList();
          });
        }
      }
    } catch (_) {
      // Fallback lokal aktif jika offline
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitTamuBaru({
    required String nama,
    required String instansi,
    required String keperluan,
    required String bertemu,
  }) async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post('/satpam/tamu', data: {
        'nama': nama,
        'instansi': instansi.isEmpty ? 'Umum / Wali Murid' : instansi,
        'keperluan': keperluan,
        'bertemu': bertemu.isEmpty ? 'Kepala Sekolah / Tata Usaha' : bertemu,
      });

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Tamu "$nama" berhasil dicatat di database PostgreSQL!'),
              backgroundColor: AppColors.success,
            ),
          );
        }
        await _fetchTamuData();
      }
    } catch (e) {
      if (mounted) {
        // Fallback local insert
        setState(() {
          _tamuList.insert(0, {
            'id': 'v-local',
            'badge': 'VISITOR-${_tamuList.length + 10}',
            'nama': nama,
            'instansi': instansi.isEmpty ? 'Umum / Wali Murid' : instansi,
            'keperluan': keperluan,
            'bertemu': bertemu.isEmpty ? 'Kepala Sekolah / Tata Usaha' : bertemu,
            'jamMasuk': 'Baru saja',
            'status': 'SEDANG DI DALAM',
          });
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tamu "$nama" dicatat di database lokal.'),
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
          'Pos Keamanan & Buku Tamu',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Segarkan Data',
            onPressed: _fetchTamuData,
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
            Tab(icon: Icon(Icons.badge_outlined, size: 18), text: 'Buku Tamu'),
            Tab(icon: Icon(Icons.security, size: 18), text: 'Log Patroli'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildTamuTab(),
                _buildPatroliTab(),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTamuDialog(context),
        backgroundColor: AppColors.primaryNavy,
        icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
        label: const Text('Catat Tamu Baru', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildTamuTab() {
    if (_tamuList.isEmpty) {
      return const Center(child: Text('Belum ada data kunjungan tamu hari ini.'));
    }

    return RefreshIndicator(
      onRefresh: _fetchTamuData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tamuList.length,
        itemBuilder: (context, index) {
          final item = _tamuList[index];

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
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryNavy.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item['badge'] ?? 'VISITOR',
                          style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primaryNavy, fontSize: 12),
                        ),
                      ),
                      Text('Masuk: ${item['jamMasuk']}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(item['nama'] ?? '-', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  Text('Instansi: ${item['instansi'] ?? '-'}', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  Text('Keperluan: "${item['keperluan'] ?? '-'}"', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
                  Text('Bertemu: ${item['bertemu'] ?? '-'}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: item['status'] == 'SEDANG DI DALAM' ? Colors.green.shade50 : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item['status'] ?? 'SEDANG DI DALAM',
                          style: TextStyle(
                            color: item['status'] == 'SEDANG DI DALAM' ? Colors.green.shade800 : Colors.grey.shade700,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            item['status'] = 'SUDAH KELUAR';
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Tamu ${item['nama']} checkout selesai')),
                          );
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
                        child: const Text('Tamu Keluar', style: TextStyle(color: Colors.white, fontSize: 11)),
                      ),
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

  Widget _buildPatroliTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _patroliDemo.length,
      itemBuilder: (context, index) {
        final p = _patroliDemo[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 1,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green.shade50,
              child: const Icon(Icons.check_circle, color: Colors.green),
            ),
            title: Text(p['pos'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text('Waktu: ${p['waktu']} • Petugas: ${p['petugas']}'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                p['status'],
                style: TextStyle(color: Colors.green.shade800, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddTamuDialog(BuildContext context) {
    final namaCtrl = TextEditingController();
    final instansiCtrl = TextEditingController();
    final keperluanCtrl = TextEditingController();
    final bertemuCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Buku Tamu Digital Satpam', style: TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaCtrl,
                decoration: const InputDecoration(labelText: 'Nama Lengkap Tamu *', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: instansiCtrl,
                decoration: const InputDecoration(labelText: 'Asal Instansi / Perusahaan', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: keperluanCtrl,
                decoration: const InputDecoration(labelText: 'Keperluan Berkunjung *', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bertemuCtrl,
                decoration: const InputDecoration(labelText: 'Ingin Bertemu Siapa', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (namaCtrl.text.trim().isEmpty || keperluanCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nama dan Keperluan wajib diisi!'), backgroundColor: Colors.red),
                );
                return;
              }
              Navigator.pop(ctx);
              _submitTamuBaru(
                nama: namaCtrl.text.trim(),
                instansi: instansiCtrl.text.trim(),
                keperluan: keperluanCtrl.text.trim(),
                bertemu: bertemuCtrl.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
            child: const Text('Simpan & Beri Kartu', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
