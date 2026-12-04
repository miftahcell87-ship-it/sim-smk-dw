import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';

class LabIpasScreen extends ConsumerStatefulWidget {
  const LabIpasScreen({super.key});

  @override
  ConsumerState<LabIpasScreen> createState() => _LabIpasScreenState();
}

class _LabIpasScreenState extends ConsumerState<LabIpasScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _alatList = [
    {
      'nama': 'Mikroskop Binokuler Pembesaran 1000x',
      'kategori': 'Sains Biologi',
      'jumlah': '15 Unit',
      'kondisi': '14 Baik, 1 Perlu Pembersihan Lensa',
      'lokasi': 'Lemari Kaca Optik Lemari A',
      'kalibrasi': 'Terkalibrasi Juli 2026',
    },
    {
      'nama': 'Neraca Ohaus 4 Lengan Presisi 0.01g',
      'kategori': 'Pengukuran Fisika',
      'jumlah': '10 Unit',
      'kondisi': 'Baik & Akurat',
      'lokasi': 'Meja Preparasi Fisika',
      'kalibrasi': 'Terkalibrasi Agustus 2026',
    },
    {
      'nama': 'Digital pH Meter & TDS Tester Air Bersih',
      'kategori': 'Analisa Lingkungan',
      'jumlah': '8 Unit',
      'kondisi': 'Sangat Baik (Baterai Baru)',
      'lokasi': 'Box Kit Uji Air Lapangan',
      'kalibrasi': 'Kalibrasi Buffer pH 4.0 & 7.0',
    },
    {
      'nama': 'Soil Tester & Hygrometer Pengukur Kesuburan Tanah',
      'kategori': 'Agro-Sains & Lingkungan',
      'jumlah': '6 Unit',
      'kondisi': 'Baik',
      'lokasi': 'Rak Praktikum Tanah Kopi',
      'kalibrasi': 'Siap Praktik Lapangan',
    },
  ];

  final List<Map<String, dynamic>> _reagenK3List = [
    {
      'nama': 'Indikator Universal & Kertas Lakmus (Merah/Biru)',
      'kategori': 'Bahan Habis Pakai',
      'stok': '24 Buku',
      'kondisi': 'Tersimpan Kering',
      'lokasi': 'Lemari K3 Bahan Kimia',
      'keamanan': '🟢 Bahan Tidak Berbahaya',
    },
    {
      'nama': 'Larutan Asam Klorida (HCl 0.1 M) & NaOH 0.1 M',
      'kategori': 'Reagen Titrasi Asam Basa',
      'stok': '5 Botol @ 500ml',
      'kondisi': 'Segel Rapat & Dilabeli',
      'lokasi': 'Lemari Asam Berventilasi K3',
      'keamanan': '🟡 Korosif Ringan (Wajib Sarung Tangan & Kacamata)',
    },
    {
      'nama': 'Kotak P3K Laboratorium & Eye Washer Darurat',
      'kategori': 'Keselamatan K3',
      'stok': 'Lengkap',
      'kondisi': 'Siap Siaga 100%',
      'lokasi': 'Dekat Wastafel Pintu Keluar',
      'keamanan': '🟢 Standar Keselamatan Terpenuhi',
    },
  ];

  final List<Map<String, dynamic>> _projekPjbl = [
    {
      'judul': 'Uji Kualitas Air Bersih Sumur & Saluran Irigasi Sekolah',
      'kelas': 'X TSM 1 & X TKJ 1',
      'guru': 'Ibu Dewi Anggraini, S.Pd.',
      'parameter': 'pH 7.2 • TDS 145 ppm • Suhu 24.5°C (Kategori Layak)',
      'status': 'SELESAI & LAPORAN DISUSUN',
      'statusColor': Colors.green,
    },
    {
      'judul': 'Analisa Kadar pH & Kesuburan Tanah Perkebunan Kopi Kromengan',
      'kelas': 'X TSM 2',
      'guru': 'Bpk. Hendro Wicaksono, M.Pd.',
      'parameter': 'pH 6.1 (Sedikit Asam) • Rekomendasi: Pemupukan Organik Dolomit',
      'status': 'PENGAMBILAN DATA LAPANGAN',
      'statusColor': Colors.orange,
    },
    {
      'judul': 'Pemanfaatan Limbah Organik Kantin Menjadi Pupuk Kompos Bokashi',
      'kelas': 'X TKJ 2',
      'guru': 'Ibu Dewi Anggraini, S.Pd.',
      'parameter': 'Fermentasi EM4 hari ke-12 • Suhu 38°C • Bebas Bau',
      'status': 'INKUBASI FERMENTASI',
      'statusColor': Colors.blue,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchLabIpas();
  }

  Future<void> _fetchLabIpas() async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/lab', queryParameters: {'jenisLab': 'LAB_IPAS'});
      final data = res.data?['data'];
      if (data is Map && mounted) {
        final inv = data['inventaris'] as List?;
        final prk = data['praktikum'] as List?;
        if (inv != null && inv.isNotEmpty) {
          setState(() {
            _alatList
              ..clear()
              ..addAll(inv.map((e) => {
                'nama': e['nama']?.toString() ?? 'Alat Lab',
                'kategori': e['kategori']?.toString() ?? 'Sains & IPAS',
                'jumlah': '${e['stok'] ?? 1} ${e['satuan'] ?? 'Unit'}',
                'kondisi': e['kondisi']?.toString() ?? 'BAIK',
                'lokasi': e['lokasi']?.toString() ?? 'Lab IPAS',
                'kalibrasi': 'Tersinkron Database',
              }));
          });
        }
        if (prk != null && prk.isNotEmpty) {
          setState(() {
            _projekPjbl
              ..clear()
              ..addAll(prk.map((p) => {
                'judul': p['judul']?.toString() ?? 'Praktikum IPAS',
                'kelas': p['kelas']?.toString() ?? '-',
                'guru': p['guruNama']?.toString() ?? 'Guru IPAS',
                'parameter': p['materi']?.toString() ?? '-',
                'status': p['status']?.toString() ?? 'TERJADWAL',
                'statusColor': Colors.green,
              }));
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetch lab ipas: $e');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lab IPAS & Sains Terapan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            Text('Praktikum Sains Alam, Uji Lingkungan & Projek PjBL', style: TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accentGold,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(icon: Icon(Icons.biotech_rounded, size: 18), text: 'Alat Sains & Kalibrasi'),
            Tab(icon: Icon(Icons.health_and_safety_rounded, size: 18), text: 'Bahan Kimia & K3'),
            Tab(icon: Icon(Icons.eco_rounded, size: 18), text: 'Projek Lingkungan PjBL'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAlatTab(),
          _buildReagenTab(),
          _buildProjekTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Membuka formulir jadwal eksperimen sains & jobsheet IPAS...'),
              backgroundColor: AppColors.primary,
            ),
          );
        },
        backgroundColor: Colors.teal.shade700,
        icon: const Icon(Icons.science_outlined, color: Colors.white),
        label: const Text('Jadwal Eksperimen', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildAlatTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _alatList.length,
      itemBuilder: (context, index) {
        final item = _alatList[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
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
                        color: Colors.teal.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item['kategori'] as String,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.teal.shade800),
                      ),
                    ),
                    Text(
                      item['jumlah'] as String,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.teal.shade800),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item['nama'] as String,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                Text('Lokasi: ${item['lokasi']}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const Divider(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Status: ${item['kondisi']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    Text(item['kalibrasi'] as String, style: const TextStyle(fontSize: 11, color: Color(0xFF0D9488), fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReagenTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _reagenK3List.length,
      itemBuilder: (context, index) {
        final r = _reagenK3List[index];
        return Card(
          elevation: 1.5,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: CircleAvatar(
              backgroundColor: Colors.teal.shade50,
              child: const Icon(Icons.sanitizer_outlined, color: Colors.teal),
            ),
            title: Text(
              r['nama'] as String,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Stok: ${r['stok']} • Tempat: ${r['lokasi']}', style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 4),
                Text(r['keamanan'] as String, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProjekTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _projekPjbl.length,
      itemBuilder: (context, index) {
        final p = _projekPjbl[index];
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
                        color: (p['statusColor'] as Color).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        p['status'] as String,
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: p['statusColor'] as Color),
                      ),
                    ),
                    Text(
                      p['kelas'] as String,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  p['judul'] as String,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                Text('Guru Pembimbing: ${p['guru']}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.analytics_outlined, size: 16, color: Colors.teal),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          p['parameter'] as String,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
