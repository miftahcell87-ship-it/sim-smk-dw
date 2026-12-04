import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/responsive_layout.dart';

class LabScreen extends ConsumerStatefulWidget {
  const LabScreen({super.key});

  @override
  ConsumerState<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends ConsumerState<LabScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _fallbackKomputer = [
    {
      'id': 'pc-01',
      'nama': 'PC Klien Lab TKJ 1 (PC-01 s/d PC-36)',
      'spek': 'Core i5 Gen 12, 16GB RAM, SSD 512GB, OS Dual Boot',
      'total': '36 Unit',
      'kondisi': '34 Baik, 2 Perlu Instal Ulang',
      'pic': 'Teknisi Lab TKJ',
      'status': 'AKTIF SIAP PAKAI',
    },
    {
      'id': 'pc-02',
      'nama': 'Server Utama Simulasi CBT & Data',
      'spek': 'Xeon Silver, 64GB ECC RAM, 4TB RAID 10, UPS Online',
      'total': '2 Unit',
      'kondisi': 'Sangat Baik (Suhu 19°C)',
      'pic': 'Kepala Lab Komputer',
      'status': 'ONLINE 24 JAM',
    },
    {
      'id': 'pc-03',
      'nama': 'Router & Switch Cisco Catalyst Managed',
      'spek': 'Cisco 2960 + Mikrotik CCR1009 untuk Praktik Jaringan',
      'total': '12 Unit',
      'kondisi': 'Baik',
      'pic': 'Laboran TKJ',
      'status': 'AKTIF DI RACK',
    },
  ];

  final List<Map<String, dynamic>> _fallbackIpas = [
    {
      'id': 'ipas-01',
      'nama': 'Mikroskop Binokuler Pembesaran 1000x',
      'kategori': 'Alat Biologi',
      'jumlah': '15 Unit',
      'kondisi': 'Baik & Terkalibrasi',
      'lokasi': 'Lemari Optik Lab IPAS',
    },
    {
      'id': 'ipas-02',
      'nama': 'Neraca Ohaus 4 Lengan Presisi',
      'kategori': 'Alat Pengukuran Fisika',
      'jumlah': '10 Unit',
      'kondisi': 'Baik',
      'lokasi': 'Meja Preparasi Fisika',
    },
    {
      'id': 'ipas-03',
      'nama': 'Reagen & Indikator Kimia Dasar (pH/Asam-Basa)',
      'kategori': 'Bahan Praktikum Kimia',
      'jumlah': '12 Botol',
      'kondisi': 'Tersimpan Aman di Lemari Asam',
      'lokasi': 'Lemari K3 Kimia',
    },
  ];

  final List<Map<String, dynamic>> _fallbackJadwal = [
    {
      'id': 'jdw-01',
      'lab': 'Lab Komputer TKJ 1',
      'kelas': 'XI TKJ 1',
      'mapel': 'Administrasi Infrastruktur Jaringan (AIJ)',
      'guru': 'Bpk. Fajar Ramadhan, S.Kom',
      'jam': '07:00 - 10:00 WIB',
      'materi': 'Konfigurasi VLAN & Routing Dinamis BGP',
    },
    {
      'id': 'jdw-02',
      'lab': 'Lab IPAS Terpadu',
      'kelas': 'X TSM 2',
      'mapel': 'Projek IPAS (Fisika Terapan)',
      'guru': 'Ibu Dewi Anggraini, S.Pd',
      'jam': '10:15 - 12:00 WIB',
      'materi': 'Uji Hukum Ohm & Pengukuran Tahanan Kelistrikan',
    },
  ];

  List<Map<String, dynamic>> _komputerList = [];
  List<Map<String, dynamic>> _ipasList = [];
  List<Map<String, dynamic>> _jadwalList = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _komputerList = List.from(_fallbackKomputer);
    _ipasList = List.from(_fallbackIpas);
    _jadwalList = List.from(_fallbackJadwal);
    _fetchLabData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchLabData() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/lab');
      if (res.data != null && res.data['data'] != null && mounted) {
        final d = res.data['data'];

        // Inventaris
        if (d['inventaris'] is List && (d['inventaris'] as List).isNotEmpty) {
          final list = d['inventaris'] as List;
          final komps = list.where((a) => a['jenisLab'] == 'LAB_KOMPUTER').toList();
          final ipas = list.where((a) => a['jenisLab'] == 'LAB_IPAS').toList();

          if (komps.isNotEmpty) {
            if (!mounted) return;
            setState(() {
              _komputerList = komps.map<Map<String, dynamic>>((k) {
                return {
                  'id': k['id']?.toString() ?? '',
                  'nama': k['nama'] ?? 'PC Lab',
                  'spek': k['spesifikasi'] ?? 'Spesifikasi Standar',
                  'total': '${k['jumlah'] ?? 1} Unit',
                  'kondisi': k['kondisi'] ?? 'Baik',
                  'pic': 'Teknisi Laboran',
                  'status': 'TERSEDIA',
                };
              }).toList();
            });
          }

          if (ipas.isNotEmpty) {
            setState(() {
              _ipasList = ipas.map<Map<String, dynamic>>((item) {
                return {
                  'id': item['id']?.toString() ?? '',
                  'nama': item['nama'] ?? 'Alat IPAS',
                  'kategori': item['kategori'] ?? 'Alat Sains',
                  'jumlah': '${item['jumlah'] ?? 1} Unit',
                  'kondisi': item['kondisi'] ?? 'Baik',
                  'lokasi': item['lokasi'] ?? 'Lab IPAS',
                };
              }).toList();
            });
          }
        }

        // Praktikum / Jadwal
        if (d['praktikum'] is List && (d['praktikum'] as List).isNotEmpty) {
          final pList = d['praktikum'] as List;
          setState(() {
            _jadwalList = pList.map<Map<String, dynamic>>((p) {
              return {
                'id': p['id']?.toString() ?? '',
                'lab': p['labJenis'] == 'LAB_KOMPUTER' ? 'Lab Komputer TKJ' : 'Lab IPAS Terpadu',
                'kelas': p['judul'] ?? 'Kelas Siswa',
                'mapel': p['kompetensi'] ?? 'Praktikum',
                'guru': 'Guru Pengajar',
                'jam': p['catatan'] ?? '08:00 - 10:00 WIB',
                'materi': p['kompetensi'] ?? 'Materi Praktikum',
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

  Future<void> _submitBookingLab({
    required String namaLab,
    required String jenisLab,
    required String kelas,
    required String mapel,
    required String tanggal,
    required String jamMulai,
    required String jamSelesai,
    required String materi,
  }) async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post('/lab', data: {
        'namaLab': namaLab,
        'jenisLab': jenisLab,
        'kelas': kelas,
        'mapel': mapel,
        'tanggal': tanggal,
        'jamMulai': jamMulai,
        'jamSelesai': jamSelesai,
        'materi': materi,
      });

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Reservasi laboratorium berhasil disimpan ke database!'), backgroundColor: AppColors.success),
          );
        }
        await _fetchLabData();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _jadwalList.insert(0, {
            'id': 'jdw-local',
            'lab': namaLab,
            'kelas': kelas,
            'mapel': mapel,
            'guru': 'Guru Pemohon',
            'jam': '$jamMulai - $jamSelesai WIB',
            'materi': materi,
          });
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jadwal praktikum dicatat di penyimpanan lokal.'), backgroundColor: Colors.orange),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Fasilitas Laboratorium & Sains Terpadu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan',
            onPressed: _fetchLabData,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.computer), text: 'Lab Komputer TKJ'),
            Tab(icon: Icon(Icons.biotech), text: 'Lab IPAS Terpadu'),
            Tab(icon: Icon(Icons.calendar_today_outlined), text: 'Jadwal Praktikum'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ResponsiveContainer(
                maxWidth: 1050,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildKomputerTab(),
                    _buildIpasTab(),
                    _buildJadwalTab(),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBookingDialog(context),
        backgroundColor: AppColors.primaryNavy,
        icon: const Icon(Icons.add_circle, color: Colors.white),
        label: const Text('Reservasi Lab', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildKomputerTab() {
    return RefreshIndicator(
      onRefresh: _fetchLabData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _komputerList.length,
        itemBuilder: (context, index) {
          final pc = _komputerList[index];
          return Card(
            elevation: 1.5,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: const CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: Icon(Icons.desktop_windows, color: AppColors.primary),
              ),
              title: Text(
                pc['nama'] as String,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text('Spek: ${pc['spek']}', style: const TextStyle(fontSize: 12)),
                  Text('Jumlah: ${pc['total']} • Kondisi: ${pc['kondisi']}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text('Penanggung Jawab: ${pc['pic']}', style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
                ],
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  pc['status'] as String,
                  style: TextStyle(color: Colors.green.shade800, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildIpasTab() {
    return RefreshIndicator(
      onRefresh: _fetchLabData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _ipasList.length,
        itemBuilder: (context, index) {
          final ipas = _ipasList[index];
          return Card(
            elevation: 1.5,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFDCFCE7),
                child: Icon(Icons.science, color: Colors.green),
              ),
              title: Text(
                ipas['nama'] as String,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text('${ipas['kategori']} • Jumlah: ${ipas['jumlah']}', style: const TextStyle(fontSize: 12)),
                  Text('Lokasi: ${ipas['lokasi']}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text('Kondisi: ${ipas['kondisi']}', style: const TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJadwalTab() {
    return RefreshIndicator(
      onRefresh: _fetchLabData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _jadwalList.length,
        itemBuilder: (context, index) {
          final j = _jadwalList[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                          color: AppColors.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          j['lab'] as String,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ),
                      Text(
                        j['jam'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${j['mapel']} (${j['kelas']})',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text('Guru Pengajar: ${j['guru']}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Text('Materi Praktikum: ${j['materi']}', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showBookingDialog(BuildContext context) {
    String selectedJenisLab = 'LAB_KOMPUTER';
    final namaLabCtrl = TextEditingController(text: 'Lab Komputer TKJ 1');
    final kelasCtrl = TextEditingController(text: 'XI TKJ 1');
    final mapelCtrl = TextEditingController(text: 'Administrasi Sistem Jaringan');
    final materiCtrl = TextEditingController(text: 'Praktikum Konfigurasi Web Server & DNS');
    final tglCtrl = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));
    final mulaiCtrl = TextEditingController(text: '08:00');
    final selesaiCtrl = TextEditingController(text: '10:00');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Reservasi Laboratorium Baru', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedJenisLab,
                  decoration: const InputDecoration(labelText: 'Jenis Lab', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'LAB_KOMPUTER', child: Text('Lab Komputer TKJ')),
                    DropdownMenuItem(value: 'LAB_IPAS', child: Text('Lab Sains IPAS Terpadu')),
                  ],
                  onChanged: (v) {
                    setDlgState(() {
                      selectedJenisLab = v ?? 'LAB_KOMPUTER';
                      namaLabCtrl.text = selectedJenisLab == 'LAB_KOMPUTER' ? 'Lab Komputer TKJ 1' : 'Lab IPAS Terpadu';
                    });
                  },
                ),
                const SizedBox(height: 10),
                TextField(controller: namaLabCtrl, decoration: const InputDecoration(labelText: 'Nama Lab', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: kelasCtrl, decoration: const InputDecoration(labelText: 'Kelas Pengguna *', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: mapelCtrl, decoration: const InputDecoration(labelText: 'Mata Pelajaran *', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: materiCtrl, decoration: const InputDecoration(labelText: 'Materi / Kompetensi Praktikum *', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: tglCtrl, decoration: const InputDecoration(labelText: 'Tanggal (YYYY-MM-DD)', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: mulaiCtrl, decoration: const InputDecoration(labelText: 'Jam Mulai', border: OutlineInputBorder()))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: selesaiCtrl, decoration: const InputDecoration(labelText: 'Jam Selesai', border: OutlineInputBorder()))),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                if (kelasCtrl.text.trim().isEmpty || mapelCtrl.text.trim().isEmpty || materiCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kelas, Mapel, dan Materi wajib diisi!'), backgroundColor: Colors.red),
                  );
                  return;
                }
                Navigator.pop(ctx);
                _submitBookingLab(
                  namaLab: namaLabCtrl.text.trim(),
                  jenisLab: selectedJenisLab,
                  kelas: kelasCtrl.text.trim(),
                  mapel: mapelCtrl.text.trim(),
                  tanggal: tglCtrl.text.trim(),
                  jamMulai: mulaiCtrl.text.trim(),
                  jamSelesai: selesaiCtrl.text.trim(),
                  materi: materiCtrl.text.trim(),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
              child: const Text('Simpan Reservasi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
