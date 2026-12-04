import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';

class LabKomputerScreen extends ConsumerStatefulWidget {
  const LabKomputerScreen({super.key});

  @override
  ConsumerState<LabKomputerScreen> createState() => _LabKomputerScreenState();
}

class _LabKomputerScreenState extends ConsumerState<LabKomputerScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _komputerList = [
    {
      'nama': 'PC Klien Lab TKJ 1 (PC-01 s/d PC-36)',
      'spek': 'Intel Core i5 Gen 12, 16GB DDR4, NVMe 512GB, Dual Boot OS (Windows 11 & Debian 12)',
      'total': '36 Unit',
      'kondisi': '35 Baik, 1 Perlu Re-image VHD',
      'pic': 'Teknisi Lab TKJ',
      'status': 'SIAP KBM & CBT',
      'ipRange': '192.168.10.10 - 192.168.10.46',
    },
    {
      'nama': 'Server Utama Simulasi CBT & Data VHD',
      'spek': 'Intel Xeon Silver, 64GB ECC RAM, 4TB RAID-10 SSD Enterprise, Dual PSU Redundant',
      'total': '2 Unit',
      'kondisi': 'Sangat Baik (Suhu Ruang 19°C)',
      'pic': 'Kepala Lab Komputer',
      'status': 'ONLINE 24 JAM',
      'ipRange': '192.168.10.2 (Master Server)',
    },
    {
      'nama': 'Rack Switch Cisco Catalyst & Router Mikrotik',
      'spek': 'Cisco WS-C2960X-48TD-L Gigabit + Mikrotik CCR1009-7G-1C-1S+ Cloud Core',
      'total': '12 Unit',
      'kondisi': 'Baik & Terkonfigurasi VLAN',
      'pic': 'Laboran TKJ',
      'status': 'AKTIF DI RACK UTAMA',
      'ipRange': 'Gateway 192.168.10.1',
    },
    {
      'nama': 'Perangkat Trainer Fiber Optik (FO) & Fusion Splicer',
      'spek': 'Optical Fusion Splicer Tumtec + OTDR Mini + Power Meter OPM & VFL',
      'total': '3 Set',
      'kondisi': 'Baik & Kalibrasi 2026',
      'pic': 'Guru Produktif TKJ',
      'status': 'SIAP PRAKTIK FO',
      'ipRange': 'Non-IP Perangkat Pasif',
    },
  ];

  final List<Map<String, dynamic>> _jadwalKbm = [
    {
      'hari': 'Senin',
      'jam': '07:00 - 10:00 WIB',
      'kelas': 'XI TKJ 1',
      'mapel': 'Administrasi Infrastruktur Jaringan (AIJ)',
      'guru': 'Bpk. Fajar Ramadhan, S.Kom.',
      'materi': 'Konfigurasi VLAN Trunking & Inter-VLAN Routing Mikrotik',
      'lab': 'Lab Komputer 1',
    },
    {
      'hari': 'Senin',
      'jam': '10:15 - 13:00 WIB',
      'kelas': 'XII TKJ 2',
      'mapel': 'Teknologi Layanan Jaringan (TLJ)',
      'guru': 'Achmad Fauzan, S.Kom.',
      'materi': 'Instalasi Server VoIP Asterisk & Softphone SIP',
      'lab': 'Lab Komputer 1',
    },
    {
      'hari': 'Selasa',
      'jam': '07:00 - 11:30 WIB',
      'kelas': 'X TKJ',
      'mapel': 'Dasar-Dasar Kejuruan TKJ',
      'guru': 'Ibu Nurul Aini, S.T.',
      'materi': 'Crimping Kabel UTP Cat6 T568B & Fluke Cable Tester Test',
      'lab': 'Lab Komputer 2 (Hardware)',
    },
  ];

  final List<Map<String, dynamic>> _ukkChecklist = [
    {
      'item': 'PC Klien Peserta UKK (36 Unit Siap Pakai)',
      'kategori': 'Hardware',
      'target': '36 Unit',
      'realisasi': '36 Unit',
      'status': 'READY',
      'statusColor': Colors.green,
    },
    {
      'item': 'RouterBoard Mikrotik RB952Ui / hAP ac lite per meja',
      'kategori': 'Jaringan',
      'target': '36 Unit',
      'realisasi': '36 Unit',
      'status': 'READY',
      'statusColor': Colors.green,
    },
    {
      'item': 'Crimping Tool, Stripper & Tester Kabel LAN',
      'kategori': 'Alat Praktik',
      'target': '20 Unit',
      'realisasi': '18 Unit Baik, 2 Baru',
      'status': 'READY',
      'statusColor': Colors.green,
    },
    {
      'item': 'Koneksi Internet Dedicated Bandwidth Uji Kompetensi',
      'kategori': 'Infrastruktur',
      'target': '100 Mbps Dedicated',
      'realisasi': '100 Mbps Stabil',
      'status': 'READY',
      'statusColor': Colors.green,
    },
    {
      'item': 'Penguji Eksternal Industri (DUDI Mitra PT Telkom / ISP)',
      'kategori': 'Penguji',
      'target': '2 Asesor Industri',
      'realisasi': 'Terkonfirmasi',
      'status': 'CONFIRMED',
      'statusColor': Colors.blue,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchLabKomputer();
  }

  Future<void> _fetchLabKomputer() async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/lab', queryParameters: {'jenisLab': 'LAB_KOMPUTER'});
      final data = res.data?['data'];
      if (data is Map && mounted) {
        final inv = data['inventaris'] as List?;
        final jdw = data['jadwalPenggunaan'] as List?;
        if (inv != null && inv.isNotEmpty) {
          setState(() {
            _komputerList
              ..clear()
              ..addAll(inv.map((e) => {
                'nama': e['nama']?.toString() ?? 'Perangkat Lab',
                'spek': e['spesifikasi']?.toString() ?? e['kategori']?.toString() ?? '-',
                'total': '${e['stok'] ?? 1} ${e['satuan'] ?? 'Unit'}',
                'kondisi': e['kondisi']?.toString() ?? 'BAIK',
                'pic': 'Kepala Lab Komputer',
                'status': 'TERDATA DI SERVER',
                'ipRange': e['lokasi']?.toString() ?? 'Lab Komputer',
              }));
          });
        }
        if (jdw != null && jdw.isNotEmpty) {
          setState(() {
            _jadwalKbm
              ..clear()
              ..addAll(jdw.map((j) => {
                'hari': j['hari']?.toString() ?? 'Senin',
                'jam': '${j['jamMulai'] ?? '07:00'} - ${j['jamSelesai'] ?? '10:00'} WIB',
                'kelas': j['kelas']?.toString() ?? '-',
                'mapel': j['mapel']?.toString() ?? '-',
                'guru': j['guruNama']?.toString() ?? '-',
                'materi': j['materi']?.toString() ?? '-',
                'lab': j['namaLab']?.toString() ?? 'Lab Komputer',
              }));
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetch lab komputer: $e');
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
            Text('Lab Komputer & Jaringan (TKJ)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            Text('Pusat Server CBT, Perangkat Jaringan & KBM Vokasi', style: TextStyle(fontSize: 11, color: Colors.white70)),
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
            Tab(icon: Icon(Icons.computer_rounded, size: 18), text: 'Inventaris PC & Server'),
            Tab(icon: Icon(Icons.schedule_rounded, size: 18), text: 'Jadwal & Reservasi Lab'),
            Tab(icon: Icon(Icons.verified_rounded, size: 18), text: 'Pemeliharaan & UKK TKJ'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildInventarisTab(),
          _buildJadwalTab(),
          _buildUkkTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Membuka formulir peminjaman perangkat router/kabel lab TKJ...'),
              backgroundColor: AppColors.primary,
            ),
          );
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        label: const Text('Pinjam Alat / Booking Lab', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildInventarisTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _komputerList.length,
      itemBuilder: (context, index) {
        final item = _komputerList[index];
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
                        color: Colors.blue.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item['status'] as String,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    ),
                    Text(
                      item['total'] as String,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item['nama'] as String,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 6),
                Text(item['spek'] as String, style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('IP Subnet: ${item['ipRange']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0D9488))),
                    Text('PIC: ${item['pic']}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Kondisi: ${item['kondisi']}', style: const TextStyle(fontSize: 11, color: Colors.black87)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildJadwalTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _jadwalKbm.length,
      itemBuilder: (context, index) {
        final j = _jadwalKbm[index];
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
                        '${j['hari']} • ${j['lab']}',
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
                  '${j['mapel']} — Kelas ${j['kelas']}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                Text('Guru Pengampu: ${j['guru']}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 6),
                Text('Topik Praktikum: ${j['materi']}', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildUkkTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0F766E), Color(0xFF115E59)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: const [
                Icon(Icons.workspace_premium_rounded, color: Colors.amber, size: 36),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'UJI KOMPETENSI KEAHLIAN (UKK) TKJ',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Paket 4: Rancang Bangun Jaringan Enterprise Berbasis VLAN, Routing Dinamis & Hotspot Server',
                        style: TextStyle(fontSize: 11, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Checklist Kesiapan Fasilitas & Perangkat Ujian',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _ukkChecklist.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final ukk = _ukkChecklist[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: ukk['statusColor'] as Color, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ukk['item'] as String,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Kategori: ${ukk['kategori']} • Capaian: ${ukk['realisasi']}',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (ukk['statusColor'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        ukk['status'] as String,
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: ukk['statusColor'] as Color),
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
}
