import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/responsive_layout.dart';

class TransportasiScreen extends ConsumerStatefulWidget {
  const TransportasiScreen({super.key});

  @override
  ConsumerState<TransportasiScreen> createState() => _TransportasiScreenState();
}

class _TransportasiScreenState extends ConsumerState<TransportasiScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _fallbackArmada = [
    {
      'id': 'armada-01',
      'nama': 'Bus Sekolah 01 (Isuzu Elf Long)',
      'plat': 'B 7102 SAS',
      'kapasitas': '19 Kursi',
      'sopir': 'Pak Joko Susilo',
      'kontak': '0812-8899-7711',
      'rute': 'Rute A (Kepanjen - Sumberpucung - Sekolah)',
      'status': 'OPERASIONAL AKTIF',
      'kondisi': 'BAIK',
    },
    {
      'id': 'armada-02',
      'nama': 'Minibus Sekolah 02 (Toyota HiAce)',
      'plat': 'B 7103 SAS',
      'kapasitas': '15 Kursi',
      'sopir': 'Pak Agus Waluyo',
      'kontak': '0813-7722-3344',
      'rute': 'Rute B (Wagir - Ngajum - Kromengan)',
      'status': 'OPERASIONAL AKTIF',
      'kondisi': 'BAIK',
    },
    {
      'id': 'armada-03',
      'nama': 'Mobil Dinas Operasional (Toyota Avanza)',
      'plat': 'B 1205 SMK',
      'kapasitas': '7 Kursi',
      'sopir': 'Pak Bambang',
      'kontak': '0815-6677-8899',
      'rute': 'Operasional Dinas Guru & Tamu Industri',
      'status': 'STANDBY DI POOL',
      'kondisi': 'BAIK',
    },
  ];

  final List<Map<String, dynamic>> _fallbackTrip = [
    {
      'id': 'trip-01',
      'armada': 'Bus 01 - Rute A',
      'jenis': 'Jemput Pagi',
      'waktu': '06:15 - 06:50 WIB',
      'status': 'TIBA DI SEKOLAH',
      'penumpang': '18 Siswa',
      'catatan': 'Tepat waktu, lancar tanpa kendala cuaca',
    },
    {
      'id': 'trip-02',
      'armada': 'Minibus 02 - Rute B',
      'jenis': 'Jemput Pagi',
      'waktu': '06:20 - 06:55 WIB',
      'status': 'TIBA DI SEKOLAH',
      'penumpang': '14 Siswa',
      'catatan': '1 siswa izin tidak naik (sakit)',
    },
  ];

  List<Map<String, dynamic>> _armadaList = [];
  List<Map<String, dynamic>> _tripList = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _armadaList = List.from(_fallbackArmada);
    _tripList = List.from(_fallbackTrip);
    _fetchTransportasiData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchTransportasiData() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/transportasi');
      if (res.data != null && res.data['data'] != null && mounted) {
        final d = res.data['data'];

        if (d['kendaraan'] is List && (d['kendaraan'] as List).isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _armadaList = (d['kendaraan'] as List).map<Map<String, dynamic>>((k) {
              return {
                'id': k['id']?.toString() ?? '',
                'nama': k['namaKendaraan'] ?? 'Kendaraan',
                'plat': k['platNomor'] ?? '-',
                'kapasitas': '${k['kapasitas'] ?? 15} Kursi',
                'sopir': k['sopirNama'] ?? 'Sopir Sekolah',
                'kontak': k['sopirKontak'] ?? '0812-3456-7890',
                'rute': k['rute']?['namaRute'] ?? 'Rute Operasional',
                'status': k['statusOperasional'] ?? 'OPERASIONAL AKTIF',
                'kondisi': k['kondisi'] ?? 'BAIK',
              };
            }).toList();
          });
        }

        if (d['tripHariIni'] is List && (d['tripHariIni'] as List).isNotEmpty) {
          setState(() {
            _tripList = (d['tripHariIni'] as List).map<Map<String, dynamic>>((t) {
              final jam = t['jamBerangkat'] != null
                  ? DateTime.tryParse(t['jamBerangkat'].toString())?.toLocal().toString().substring(11, 16) ?? '07:00'
                  : '07:00';
              return {
                'id': t['id']?.toString() ?? '',
                'armada': t['kendaraan']?['namaKendaraan'] ?? 'Bus Sekolah',
                'jenis': t['jenis'] ?? 'Trip Reguler',
                'waktu': '$jam WIB',
                'status': t['status'] ?? 'DALAM_PERJALANAN',
                'penumpang': '${t['jumlahPenumpang'] ?? 15} Penumpang',
                'catatan': t['catatan'] ?? 'Operasional lancar',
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

  Future<void> _submitTripBaru({
    required String kendaraanId,
    required String jenis,
    required String catatan,
  }) async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post('/transportasi', data: {
        'kendaraanId': kendaraanId,
        'jenis': jenis,
        'catatan': catatan,
      });

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Trip armada berhasil dimulai di server!'), backgroundColor: AppColors.success),
          );
        }
        await _fetchTransportasiData();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _tripList.insert(0, {
            'id': 'trip-local',
            'armada': 'Armada Pilihan',
            'jenis': jenis,
            'waktu': 'Baru saja',
            'status': 'DALAM PERJALANAN',
            'penumpang': '15 Siswa',
            'catatan': catatan,
          });
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip armada dicatat di lokal.'), backgroundColor: Colors.orange),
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
        title: const Text('Transportasi & Sopir Sekolah', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Segarkan',
            onPressed: _fetchTransportasiData,
          ),
          IconButton(
            icon: const Icon(Icons.map_outlined, color: Colors.white),
            tooltip: 'Live Tracking Peta Armada',
            onPressed: () => context.push('/campus-map'),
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
            Tab(icon: Icon(Icons.directions_bus, size: 18), text: 'Armada & Rute'),
            Tab(icon: Icon(Icons.route_outlined, size: 18), text: 'Trip Perjalanan'),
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
                    _buildArmadaTab(),
                    _buildTripTab(),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showMulaiTripDialog(context),
        backgroundColor: AppColors.primaryNavy,
        icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
        label: const Text('Mulai Trip Armada', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildArmadaTab() {
    return RefreshIndicator(
      onRefresh: _fetchTransportasiData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _armadaList.length,
        itemBuilder: (context, index) {
          final item = _armadaList[index];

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
                      Expanded(
                        child: Text(item['nama'] ?? '-', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item['plat'] ?? '-',
                          style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Rute: ${item['rute'] ?? '-'}', style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w600)),
                  Text('Sopir: ${item['sopir'] ?? '-'} (${item['kontak'] ?? '-'})', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Kapasitas: ${item['kapasitas'] ?? '-'}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryNavy.withAlpha(20),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item['status'] ?? 'OPERASIONAL',
                          style: const TextStyle(color: AppColors.primaryNavy, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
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

  Widget _buildTripTab() {
    return RefreshIndicator(
      onRefresh: _fetchTransportasiData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tripList.length,
        itemBuilder: (context, index) {
          final trip = _tripList[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 1,
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryNavy.withAlpha(20),
                child: const Icon(Icons.directions_bus_filled, color: AppColors.primaryNavy),
              ),
              title: Text(trip['armada'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text('${trip['jenis']} • Waktu: ${trip['waktu']} • ${trip['penumpang']}', style: const TextStyle(fontSize: 12)),
                  Text('Catatan: ${trip['catatan']}', style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey.shade600)),
                ],
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  trip['status'] ?? 'BERJALAN',
                  style: TextStyle(color: Colors.green.shade800, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showMulaiTripDialog(BuildContext context) {
    String selectedKendaraanId = _armadaList.isNotEmpty ? _armadaList[0]['id'] : 'armada-01';
    final jenisCtrl = TextEditingController(text: 'Jemput Siswa Pagi');
    final catatanCtrl = TextEditingController(text: 'Perjalanan aman terkendali');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Mulai Trip Armada Baru', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedKendaraanId,
              decoration: const InputDecoration(labelText: 'Pilih Armada', border: OutlineInputBorder()),
              items: _armadaList.map((a) {
                return DropdownMenuItem<String>(
                  value: a['id'],
                  child: Text(a['nama']),
                );
              }).toList(),
              onChanged: (val) => selectedKendaraanId = val ?? selectedKendaraanId,
            ),
            const SizedBox(height: 12),
            TextField(controller: jenisCtrl, decoration: const InputDecoration(labelText: 'Jenis Trip (Jemput/Antar/Dinas)', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: catatanCtrl, decoration: const InputDecoration(labelText: 'Catatan Perjalanan', border: OutlineInputBorder())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _submitTripBaru(
                kendaraanId: selectedKendaraanId,
                jenis: jenisCtrl.text.trim(),
                catatan: catatanCtrl.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
            child: const Text('Mulai Perjalanan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
