import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/responsive_layout.dart';

class BengkelScreen extends ConsumerStatefulWidget {
  const BengkelScreen({super.key});

  @override
  ConsumerState<BengkelScreen> createState() => _BengkelScreenState();
}

class _BengkelScreenState extends ConsumerState<BengkelScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  bool _isLoading = false;
  List<dynamic> _pesananList = [];
  List<dynamic> _produkList = [];
  Map<String, dynamic> _omsetData = {};

  // Status Pit Stall Bengkel Fisik
  final List<Map<String, dynamic>> _pitStallList = [
    {
      'pit': 'Pit 1 (Lift Hidrolik)',
      'status': 'TERISI',
      'motor': 'Honda Vario 160 (N 4129 SAS)',
      'mekanik': 'M. Rizky & Dimas (XI TBSM 1)',
      'pengerjaan': 'Servis CVT & Ganti Kampas Rem',
    },
    {
      'pit': 'Pit 2 (Tune-Up Injeksi)',
      'status': 'TERSEDIA',
      'motor': 'Stall Kosong / Siap Menerima Order',
      'mekanik': 'Standby: Wahyu H. (XII TBSM 1)',
      'pengerjaan': 'Siap Service',
    },
    {
      'pit': 'Pit 3 (Quick Service & Oli)',
      'status': 'TERISI',
      'motor': 'Yamaha NMAX 155 (N 6890 SMK)',
      'mekanik': 'Ahmad Fauzi (XII TBSM 2)',
      'pengerjaan': 'Ganti Oli & Scan Injeksi OBD2',
    },
  ];

  // Daftar Rekapitulasi Komisi Jasa Siswa Teknisi
  final List<Map<String, dynamic>> _komisiSiswaList = [
    {
      'nama': 'M. Rizky',
      'kelas': 'XI TBSM 1',
      'totalOrder': 4,
      'unit': 'TBSM',
      'nominalKomisi': 80000,
      'status': 'DITRANSFER',
      'metode': 'SAS Pay E-Wallet',
      'tanggalTransfer': '28 Sep 2026',
    },
    {
      'nama': 'Dimas Aditya',
      'kelas': 'XI TBSM 1',
      'totalOrder': 4,
      'unit': 'TBSM',
      'nominalKomisi': 80000,
      'status': 'DITRANSFER',
      'metode': 'SAS Pay E-Wallet',
      'tanggalTransfer': '28 Sep 2026',
    },
    {
      'nama': 'Ahmad Fauzi',
      'kelas': 'XII TBSM 2',
      'totalOrder': 3,
      'unit': 'TBSM',
      'nominalKomisi': 60000,
      'status': 'DITRANSFER',
      'metode': 'SAS Pay E-Wallet',
      'tanggalTransfer': '28 Sep 2026',
    },
    {
      'nama': 'Citra Amelia',
      'kelas': 'XII TKJ 2',
      'totalOrder': 2,
      'unit': 'TKJ',
      'nominalKomisi': 50000,
      'status': 'DITRANSFER',
      'metode': 'SAS Pay E-Wallet',
      'tanggalTransfer': '28 Sep 2026',
    },
    {
      'nama': 'Farhan Nugraha',
      'kelas': 'XII TKJ 2',
      'totalOrder': 2,
      'unit': 'TKJ',
      'nominalKomisi': 50000,
      'status': 'DITRANSFER',
      'metode': 'SAS Pay E-Wallet',
      'tanggalTransfer': '28 Sep 2026',
    },
  ];

  final List<Map<String, dynamic>> _fallbackPesanan = [
    {
      'id': 'wo-tbsm-001',
      'nomorNota': 'WO-2026-001',
      'pelanggan': 'Ibu Ratna Dewi',
      'telepon': '081234567890',
      'itemPesanan': 'Honda Vario 160 (Nopol N 4129 SAS)',
      'keluhan': 'Tarikan gas gredek & rem belakang bunyi berdecit',
      'tindakan': 'Servis CVT, ganti roller & ganti kampas rem belakang',
      'totalBiaya': 125000,
      'biayaJasa': 40000,
      'biayaSparepart': 85000,
      'status': 'DIKERJAKAN_SISWA',
      'teknisiSiswa': 'M. Rizky & Dimas (XI TBSM 1)',
      'pembimbingGuru': 'Drs. Eko Prasetyo, M.T.',
      'stall': 'Pit 1 (Lift Hidrolik)',
      'unit': {'nama': 'TEFA Bengkel Motor TBSM (Dharma Wanita Motor)', 'bidang': 'TBSM'},
    },
    {
      'id': 'wo-tkj-002',
      'nomorNota': 'WO-2026-002',
      'pelanggan': 'Bpk. Hendra Gunawan',
      'telepon': '085712345678',
      'itemPesanan': 'Laptop Asus VivoBook 14 (Lab Komputer)',
      'keluhan': 'Layar biru (BSOD), lambat, dan kipas berisik',
      'tindakan': 'Instal ulang Windows 11 Pro, bersihkan heatsink & ganti thermal paste',
      'totalBiaya': 125000,
      'biayaJasa': 125000,
      'biayaSparepart': 0,
      'status': 'QC_GURU',
      'teknisiSiswa': 'Citra Amelia & Farhan (XII TKJ 2)',
      'pembimbingGuru': 'Achmad Fauzan, S.Kom.',
      'stall': 'Meja Servis IT Lab 2',
      'unit': {'nama': 'TEFA IT Solution & Networking TKJ', 'bidang': 'TKJ'},
    },
    {
      'id': 'wo-tbsm-003',
      'nomorNota': 'WO-2026-003',
      'pelanggan': 'Sdr. Bagus Prasetyo',
      'telepon': '087812345678',
      'itemPesanan': 'Yamaha NMAX 155 (N 6890 SMK)',
      'keluhan': 'Ganti oli berkala & tune-up injeksi PGM-FI',
      'tindakan': 'Oli Yamalube Matic + Tune-up Scanner OBD2',
      'totalBiaya': 127000,
      'biayaJasa': 35000,
      'biayaSparepart': 92000,
      'status': 'DIAMBIL_LUNAS',
      'teknisiSiswa': 'Ahmad Fauzi (XII TBSM 2)',
      'pembimbingGuru': 'Drs. Eko Prasetyo, M.T.',
      'stall': 'Pit 3 (Quick Service & Oli)',
      'unit': {'nama': 'TEFA Bengkel Motor TBSM (Dharma Wanita Motor)', 'bidang': 'TBSM'},
    },
  ];

  final List<Map<String, dynamic>> _fallbackProduk = [
    {'nama': 'Servis Tune-up Injeksi PGM-FI', 'kategori': 'JASA', 'harga': 35000, 'unit': 'TBSM', 'stok': 999},
    {'nama': 'Paket Servis CVT Matic + Grease Belt', 'kategori': 'JASA', 'harga': 40000, 'unit': 'TBSM', 'stok': 999},
    {'nama': 'Oli Mesin AHM MPX2 Matic 0.8L', 'kategori': 'BARANG', 'harga': 52000, 'unit': 'TBSM', 'stok': 28},
    {'nama': 'Kampas Rem Belakang Vario/Beat', 'kategori': 'BARANG', 'harga': 45000, 'unit': 'TBSM', 'stok': 14},
    {'nama': 'Instalasi Ulang OS Windows 11 + Software Standar', 'kategori': 'JASA', 'harga': 50000, 'unit': 'TKJ', 'stok': 999},
    {'nama': 'Servis Hardware & Ganti Thermal Paste Cooler', 'kategori': 'JASA', 'harga': 75000, 'unit': 'TKJ', 'stok': 999},
    {'nama': 'Konektor RJ45 Cat6 + Patch Cord 3 Meter', 'kategori': 'BARANG', 'harga': 25000, 'unit': 'TKJ', 'stok': 45},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _fetchTefaData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchTefaData() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);

      // Ambil Pesanan
      final resPesanan = await client.get('/tefa/pesanan');
      if (resPesanan.data != null && resPesanan.data['data'] != null) {
        _pesananList = resPesanan.data['data'];
      }

      // Ambil Produk
      final resProduk = await client.get('/tefa/produk');
      if (resProduk.data != null && resProduk.data['data'] != null) {
        _produkList = resProduk.data['data'];
      }

      // Ambil Omset
      final resOmset = await client.get('/tefa/laporan-omset');
      if (resOmset.data != null && resOmset.data['data'] != null) {
        _omsetData = resOmset.data['data'];
      }
    } catch (_) {
      // Fallback lokal aktif
    } finally {
      if (_pesananList.isEmpty) _pesananList = List.from(_fallbackPesanan);
      if (_produkList.isEmpty) _produkList = List.from(_fallbackProduk);
      if (_omsetData.isEmpty) {
        _omsetData = {
          'totalOmsetKeseluruhan': 377000,
          'totalPesananSelesai': 2,
          'totalPesananAktif': 2,
          'totalJasaMurni': 200000,
          'totalSparepart': 177000,
          'ringkasanPerUnit': [
            {
              'namaUnit': 'TEFA Bengkel Motor TBSM (Dharma Wanita Motor)',
              'bidang': 'TBSM',
              'omsetUnit': 252000,
              'orderSelesai': 1,
              'orderAktif': 1,
            },
            {
              'namaUnit': 'TEFA IT Solution & Networking TKJ',
              'bidang': 'TKJ',
              'omsetUnit': 125000,
              'orderSelesai': 1,
              'orderAktif': 1,
            },
          ]
        };
      }
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'BARU':
        return Colors.blue;
      case 'DIKERJAKAN_SISWA':
        return Colors.orange;
      case 'QC_GURU':
        return Colors.purple;
      case 'SELESAI':
        return Colors.teal;
      case 'DIAMBIL_LUNAS':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _formatStatusLabel(String status) {
    switch (status) {
      case 'BARU':
        return 'Order Baru';
      case 'DIKERJAKAN_SISWA':
        return 'Dikerjakan Siswa';
      case 'QC_GURU':
        return 'Verifikasi QC Guru';
      case 'SELESAI':
        return 'Selesai Dikerjakan';
      case 'DIAMBIL_LUNAS':
        return 'Lunas & Diserahkan';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Teaching Factory (TEFA) & Bengkel Motor',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              'Unit Produksi & Layanan Servis Nyata Berstandar Industri',
              style: TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            tooltip: 'Segarkan Data',
            onPressed: _fetchTefaData,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accentGold,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          tabs: const [
            Tab(icon: Icon(Icons.engineering_rounded, size: 18), text: 'Work Order & Pit'),
            Tab(icon: Icon(Icons.storefront_rounded, size: 18), text: 'Katalog & Suku Cadang'),
            Tab(icon: Icon(Icons.payments_rounded, size: 18), text: 'Omset & Insentif'),
            Tab(icon: Icon(Icons.verified_outlined, size: 18), text: 'Fasilitas, K3 & UKK'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildWorkOrderTab(),
                _buildKatalogTab(),
                _buildOmsetTab(),
                _buildFasilitasUkkTab(),
              ],
            ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: _showPenerimaanServisDialog,
              backgroundColor: const Color(0xFF0F766E),
              icon: const Icon(Icons.add_task_rounded, color: Colors.white),
              label: const Text(
                'Input Order Servis Baru',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            )
          : null,
    );
  }

  // ==========================================
  // TAB 1: WORK ORDER & ANTREAN PIT BENGKEL
  // ==========================================
  Widget _buildWorkOrderTab() {
    return RefreshIndicator(
      onRefresh: _fetchTefaData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ResponsiveContainer(
              maxWidth: 1000,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // BANNER PEMBEDAAN MODUL: TEFA VS MARKETPLACE
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFCD34D)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD97706),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.build_circle_rounded, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Text(
                                    'Pusat Operasional Servis Kendaraan & Hardware TEFA',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF78350F)),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(Icons.precision_manufacturing_rounded, color: Color(0xFFD97706), size: 14),
                                ],
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Modul TEFA mengelola penerimaan motor, pengerjaan servis mekanik siswa, QC instruktur, dan SPK fisik.',
                                style: TextStyle(fontSize: 11, color: Color(0xFF92400E)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          onPressed: () => context.push('/marketplace'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF92400E),
                            side: const BorderSide(color: Color(0xFFD97706)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: const Icon(Icons.storefront_rounded, size: 16),
                          label: const Text('Buka Marketplace Produk ➔', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // STATUS PIT KERJA BENGKEL FISIK (PIT 1, PIT 2, PIT 3)
                  const Text(
                    'Status Antrean Stall / Pit Kerja Bengkel TBSM:',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: _pitStallList.map((pit) {
                      final isTerisi = pit['status'] == 'TERISI';
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isTerisi ? const Color(0xFFFECACA) : const Color(0xFFA7F3D0),
                              width: 1.5,
                            ),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    pit['pit'],
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E293B)),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isTerisi ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      isTerisi ? 'TERISI' : 'TERSEDIA',
                                      style: TextStyle(
                                        color: isTerisi ? const Color(0xFF991B1B) : const Color(0xFF166534),
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                pit['motor'],
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isTerisi ? const Color(0xFF0F172A) : const Color(0xFF166534),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                pit['mekanik'],
                                style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // WORK ORDER LIST HEADER
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daftar Perintah Kerja / Work Order (SPK) Aktif',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF0F172A)),
                      ),
                      ElevatedButton.icon(
                        onPressed: _showPenerimaanServisDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F766E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Order Servis Baru', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  ..._pesananList.map((item) => _buildOrderCard(item)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> item) {
    final status = item['status'] ?? 'BARU';
    final statusColor = _getStatusColor(status);
    final unitInfo = item['unit'] as Map<String, dynamic>?;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: statusColor.withOpacity(0.3)),
      ),
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        unitInfo?['bidang'] == 'TKJ' ? Icons.laptop_chromebook_rounded : Icons.two_wheeler_rounded,
                        color: statusColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              item['nomorNota'] ?? item['id'] ?? 'WO-TEFA',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                            ),
                            if (item['stall'] != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE2E8F0),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item['stall'],
                                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          unitInfo?['nama'] ?? 'Unit TEFA',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _formatStatusLabel(status),
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Text(
              item['itemPesanan'] ?? '-',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 4),
            Text('Keluhan: ${item['keluhan'] ?? '-'}', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
            Text('Tindakan: ${item['tindakan'] ?? '-'}', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.school_outlined, size: 16, color: Color(0xFF0F766E)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Teknisi Siswa: ${item['teknisiSiswa'] ?? '-'} • QC: ${item['pembimbingGuru'] ?? '-'}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pelanggan:', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                    Text('${item['pelanggan']} (${item['telepon']})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Estimasi Total Biaya:', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                    Text(
                      _currencyFormat.format(item['totalBiaya'] ?? 0),
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF0F766E)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Tombol Update Status & Cetak Nota
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () => _showSpkPrintDialog(item),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.receipt_long_rounded, size: 15, color: Color(0xFF475569)),
                  label: const Text('Lihat SPK / Nota', style: TextStyle(fontSize: 11, color: Color(0xFF334155), fontWeight: FontWeight.bold)),
                ),
                const Spacer(),
                if (status == 'DIKERJAKAN_SISWA')
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() => item['status'] = 'QC_GURU');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Pekerjaan diajukan ke Verifikasi QC Guru.'), backgroundColor: Colors.purple),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.verified_user_outlined, size: 14),
                    label: const Text('Kirim ke QC Guru', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                if (status == 'QC_GURU')
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() => item['status'] = 'SELESAI');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('QC Lulus! Motor selesai dan siap diambil pelanggan.'), backgroundColor: Colors.teal),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.check_circle_outline, size: 14),
                    label: const Text('Lulus QC & Siap Ambil', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                if (status == 'SELESAI')
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() => item['status'] = 'DIAMBIL_LUNAS');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Pembayaran lunas diterima dan kendaraan diserahkan!'), backgroundColor: Colors.green),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.payments_outlined, size: 14),
                    label: const Text('Terima Bayar & Lunas', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAB 2: KATALOG JASA & SPAREPART
  // ==========================================
  Widget _buildKatalogTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ResponsiveContainer(
            maxWidth: 1000,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daftar Tarif Jasa Servis & Suku Cadang Resmi TEFA',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Layanan bengkel motor TBSM & servis komputer/jaringan TKJ untuk masyarakat umum dan warga sekolah.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),
                ..._produkList.map((prod) => _buildProductTile(prod)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductTile(Map<String, dynamic> prod) {
    final isJasa = prod['kategori'] == 'JASA';
    final unit = prod['unit'] ?? 'TBSM';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (unit == 'TKJ' ? const Color(0xFF0284C7) : const Color(0xFFEA580C)).withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              unit == 'TKJ' ? Icons.laptop_mac_rounded : Icons.build_rounded,
              color: unit == 'TKJ' ? const Color(0xFF0284C7) : const Color(0xFFEA580C),
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isJasa ? const Color(0xFFDCFCE7) : const Color(0xFFE0E7FF),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isJasa ? 'JASA TEFA' : 'SPAREPART',
                        style: TextStyle(
                          color: isJasa ? const Color(0xFF166534) : const Color(0xFF3730A3),
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text('Unit $unit', style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  prod['nama'] ?? '-',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF0F172A)),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _currencyFormat.format(prod['harga'] ?? 0),
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF0F766E)),
              ),
              if (!isJasa)
                Text(
                  'Stok: ${prod['stok'] ?? 0}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 3: OMSET & TRANSPARANSI BAGI HASIL SISWA
  // ==========================================
  Widget _buildOmsetTab() {
    final totalOmset = _omsetData['totalOmsetKeseluruhan'] ?? 377000;
    final totalJasa = _omsetData['totalJasaMurni'] ?? 200000;
    final totalSparepart = _omsetData['totalSparepart'] ?? 177000;
    final orderSelesai = _omsetData['totalPesananSelesai'] ?? 2;
    final orderAktif = _omsetData['totalPesananAktif'] ?? 2;

    // Kalkulasi Bagi Hasil Jasa:
    // 40% Insentif Siswa
    final komisiSiswaTotal = (totalJasa * 0.40).round();
    // 30% Kas Unit & Bahan Bengkel
    final kasUnitTotal = (totalJasa * 0.30).round();
    // 20% Honor Guru QC
    final honorGuruTotal = (totalJasa * 0.20).round();
    // 10% Kas Sekolah
    final kasSekolahTotal = (totalJasa * 0.10).round();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ResponsiveContainer(
            maxWidth: 1000,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // KPI CARD UTAMA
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
                      BoxShadow(
                        color: const Color(0xFF0F766E).withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Omset Unit Produksi TEFA (Bulan Ini)',
                        style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _currencyFormat.format(totalOmset),
                            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text('Periode Berjalan', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricMini(
                              label: 'Total Jasa Murni',
                              value: _currencyFormat.format(totalJasa),
                              icon: Icons.handyman_rounded,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildMetricMini(
                              label: 'Modal Sparepart',
                              value: _currencyFormat.format(totalSparepart),
                              icon: Icons.inventory_2_rounded,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildMetricMini(
                              label: 'WO Selesai / Aktif',
                              value: '$orderSelesai Selesai / $orderAktif Aktif',
                              icon: Icons.assignment_turned_in_rounded,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // TRANSPARANSI BAGI HASIL JASA SERVIS (40% SISWA, 30% BENGKEL, 20% GURU, 10% SEKOLAH)
                const Text(
                  'Transparansi Alokasi Bagi Hasil Jasa Servis TEFA:',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Dihitung dari total pendapatan Jasa Servis Murni untuk insentif langsung mekanik siswa dan operasional.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      _buildBagiHasilRow(
                        persentase: '40%',
                        label: 'Insentif / Uang Saku Langsung Siswa Mekanik',
                        nominal: komisiSiswaTotal,
                        icon: Icons.account_balance_wallet_rounded,
                        color: const Color(0xFF059669),
                        keterangan: 'Dibagikan proporsional ke e-wallet SAS Pay siswa pelaksana praktikum',
                      ),
                      const Divider(height: 20),
                      _buildBagiHasilRow(
                        persentase: '30%',
                        label: 'Kas Operasional Unit & Bahan Habis Pakai',
                        nominal: kasUnitTotal,
                        icon: Icons.build_circle_rounded,
                        color: const Color(0xFF2563EB),
                        keterangan: 'Oli bekas, majun, bensin cuci sparepart, listrik & depresiasi alat',
                      ),
                      const Divider(height: 20),
                      _buildBagiHasilRow(
                        persentase: '20%',
                        label: 'Honor Guru Pembimbing & Verifikator QC',
                        nominal: honorGuruTotal,
                        icon: Icons.school_rounded,
                        color: const Color(0xFF7C3AED),
                        keterangan: 'Insentif pembimbingan praktikum & quality control keselamatan kerja',
                      ),
                      const Divider(height: 20),
                      _buildBagiHasilRow(
                        persentase: '10%',
                        label: 'Kas Sekolah & Pemeliharaan Fasilitas',
                        nominal: kasSekolahTotal,
                        icon: Icons.account_balance_rounded,
                        color: const Color(0xFFD97706),
                        keterangan: 'Reinvestasi fasilitas bengkel dan sertifikasi kejuruan siswa',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // DAFTAR REKAPITULASI KOMISI & UANG SAKU TEKNISI SISWA
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Rekapitulasi Uang Saku & Poin Siswa Mekanik',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF0F172A)),
                    ),
                    ElevatedButton.icon(
                      onPressed: _showSalurkanKomisiDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.send_to_mobile_rounded, size: 16),
                      label: const Text('Salurkan ke SAS Pay Siswa', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                ..._komisiSiswaList.map((ks) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: const Color(0xFF0F766E).withOpacity(0.12),
                          child: const Icon(Icons.person, color: Color(0xFF0F766E)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    ks['nama'],
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      ks['kelas'],
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${ks['totalOrder']} Work Order Servis • Unit ${ks['unit']}',
                                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _currencyFormat.format(ks['nominalKomisi']),
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF059669)),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.check_circle, size: 12, color: Color(0xFF059669)),
                                const SizedBox(width: 3),
                                Text(
                                  ks['metode'],
                                  style: const TextStyle(fontSize: 10, color: Color(0xFF059669), fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBagiHasilRow({
    required String persentase,
    required String label,
    required int nominal,
    required IconData icon,
    required Color color,
    required String keterangan,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      persentase,
                      style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(keterangan, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          _currencyFormat.format(nominal),
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: color),
        ),
      ],
    );
  }

  Widget _buildMetricMini({required String label, required String value, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9)),
                Text(
                  value,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DIALOG FORM PENERIMAAN SERVIS BARU (TASK 3.1)
  // ==========================================
  void _showPenerimaanServisDialog() {
    final platNomorCtrl = TextEditingController(text: 'N ');
    final pelangganCtrl = TextEditingController();
    final waCtrl = TextEditingController(text: '08');
    final keluhanCtrl = TextEditingController();
    String tipeKendaraan = 'Matic';
    String pitDipilih = 'Pit 2 (Tune-Up Injeksi)';
    String guruQC = 'Drs. Eko Prasetyo, M.T.';

    // Paket Jasa
    final Map<String, int> daftarJasa = {
      'Tune-up Injeksi PGM-FI': 35000,
      'Servis CVT Matic + Grease': 40000,
      'Ganti Oli & Cek Ringkas': 15000,
      'Overhaul / Turun Mesin': 150000,
    };
    final Set<String> jasaTerpilih = {'Tune-up Injeksi PGM-FI'};

    // Sparepart
    final Map<String, int> daftarSparepart = {
      'Oli Mesin AHM MPX2 (0.8L)': 52000,
      'Kampas Rem Belakang': 45000,
      'Roller CVT Set': 65000,
      'Busi Denso U20': 25000,
    };
    final Set<String> sparepartTerpilih = {'Oli Mesin AHM MPX2 (0.8L)'};

    // Mekanik Siswa
    final List<String> siswaTBSM = [
      'M. Rizky (XI TBSM 1)',
      'Dimas Aditya (XI TBSM 1)',
      'Ahmad Fauzi (XII TBSM 2)',
      'Wahyu Hidayat (XII TBSM 1)',
    ];
    final Set<String> mekanikTerpilih = {'M. Rizky (XI TBSM 1)', 'Dimas Aditya (XI TBSM 1)'};

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          int totalJasa = 0;
          for (var j in jasaTerpilih) {
            totalJasa += daftarJasa[j] ?? 0;
          }
          int totalSparepart = 0;
          for (var sp in sparepartTerpilih) {
            totalSparepart += daftarSparepart[sp] ?? 0;
          }
          final grandTotal = totalJasa + totalSparepart;

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFF0F766E).withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.two_wheeler_rounded, color: Color(0xFF0F766E), size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Penerimaan Servis Motor TEFA (Input Work Order)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        'Bengkel Motor Dharma Wanita Kromengan • SPK Cetak Otomatis',
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 580,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // DATA KENDARAAN & PELANGGAN
                    const Text('1. Identitas Kendaraan & Pelanggan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: platNomorCtrl,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                              labelText: 'Nomor Polisi / Plat *',
                              hintText: 'N 4129 SAS',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<String>(
                            value: tipeKendaraan,
                            decoration: const InputDecoration(
                              labelText: 'Jenis Motor',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: ['Matic', 'Bebek', 'Sport', 'Motor Listrik'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                            onChanged: (val) {
                              if (val != null) setModalState(() => tipeKendaraan = val);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: pelangganCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Nama Pelanggan *',
                              hintText: 'Bpk. / Ibu ...',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: waCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'WhatsApp Pelanggan *',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: keluhanCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Keluhan Motor Pelanggan *',
                        hintText: 'Misal: Tarikan brebet di RPM tinggi, oli rembes, rem belakang bunyi...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),

                    const Divider(height: 24),

                    // PAKET JASA
                    const Text('2. Pilihan Paket Jasa Servis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: daftarJasa.entries.map((entry) {
                        final isSelected = jasaTerpilih.contains(entry.key);
                        return FilterChip(
                          label: Text('${entry.key} (+${_currencyFormat.format(entry.value)})', style: const TextStyle(fontSize: 11)),
                          selected: isSelected,
                          selectedColor: const Color(0xFFCCFBF1),
                          checkmarkColor: const Color(0xFF0F766E),
                          onSelected: (val) {
                            setModalState(() {
                              if (val) {
                                jasaTerpilih.add(entry.key);
                              } else {
                                if (jasaTerpilih.length > 1) jasaTerpilih.remove(entry.key);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const Divider(height: 24),

                    // SPAREPART
                    const Text('3. Kebutuhan Suku Cadang / Oli', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: daftarSparepart.entries.map((entry) {
                        final isSelected = sparepartTerpilih.contains(entry.key);
                        return FilterChip(
                          label: Text('${entry.key} (+${_currencyFormat.format(entry.value)})', style: const TextStyle(fontSize: 11)),
                          selected: isSelected,
                          selectedColor: const Color(0xFFFEF3C7),
                          checkmarkColor: const Color(0xFFD97706),
                          onSelected: (val) {
                            setModalState(() {
                              if (val) {
                                sparepartTerpilih.add(entry.key);
                              } else {
                                sparepartTerpilih.remove(entry.key);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const Divider(height: 24),

                    // MEKANIK SISWA & PIT STALL
                    const Text('4. Penugasan Mekanik Siswa & Pit Kerja', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: pitDipilih,
                            decoration: const InputDecoration(
                              labelText: 'Pilih Pit Stall Bengkel',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: ['Pit 1 (Lift Hidrolik)', 'Pit 2 (Tune-Up Injeksi)', 'Pit 3 (Quick Service & Oli)'].map((p) => DropdownMenuItem(value: p, child: Text(p, style: const TextStyle(fontSize: 12)))).toList(),
                            onChanged: (val) {
                              if (val != null) setModalState(() => pitDipilih = val);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text('Pilih Teknisi Siswa yang Bertugas:', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      children: siswaTBSM.map((s) {
                        final isSel = mekanikTerpilih.contains(s);
                        return FilterChip(
                          label: Text(s, style: const TextStyle(fontSize: 11)),
                          selected: isSel,
                          selectedColor: const Color(0xFFE0E7FF),
                          checkmarkColor: const Color(0xFF3730A3),
                          onSelected: (val) {
                            setModalState(() {
                              if (val) {
                                mekanikTerpilih.add(s);
                              } else {
                                if (mekanikTerpilih.length > 1) mekanikTerpilih.remove(s);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 16),

                    // RINGKASAN BIAYA
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total Jasa Servis:', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              Text(_currencyFormat.format(totalJasa), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total Sparepart:', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              Text(_currencyFormat.format(totalSparepart), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const Divider(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Estimasi Total Biaya:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                              Text(
                                _currencyFormat.format(grandTotal),
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF0F766E)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
              ElevatedButton.icon(
                onPressed: () {
                  if (platNomorCtrl.text.trim().length <= 2 || pelangganCtrl.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Plat nomor dan nama pelanggan wajib diisi!'), backgroundColor: Colors.red),
                    );
                    return;
                  }

                  final newOrder = {
                    'id': 'wo-${DateTime.now().millisecondsSinceEpoch}',
                    'nomorNota': 'WO-2026-00${_pesananList.length + 1}',
                    'pelanggan': pelangganCtrl.text.trim(),
                    'telepon': waCtrl.text.trim(),
                    'itemPesanan': '${platNomorCtrl.text.trim().toUpperCase()} ($tipeKendaraan)',
                    'keluhan': keluhanCtrl.text.isNotEmpty ? keluhanCtrl.text.trim() : 'Servis berkala & pengecekan mesin',
                    'tindakan': jasaTerpilih.join(', ') + (sparepartTerpilih.isNotEmpty ? ' + ${sparepartTerpilih.join(', ')}' : ''),
                    'totalBiaya': grandTotal,
                    'biayaJasa': totalJasa,
                    'biayaSparepart': totalSparepart,
                    'status': 'DIKERJAKAN_SISWA',
                    'teknisiSiswa': mekanikTerpilih.join(' & '),
                    'pembimbingGuru': guruQC,
                    'stall': pitDipilih,
                    'unit': {'nama': 'TEFA Bengkel Motor TBSM (Dharma Wanita Motor)', 'bidang': 'TBSM'},
                  };

                  setState(() {
                    _pesananList.insert(0, newOrder);
                  });

                  try {
                    final client = ref.read(apiClientProvider);
                    client.post('/tefa/pesanan', data: {
                      'pelanggan': pelangganCtrl.text.trim(),
                      'telepon': waCtrl.text.trim(),
                      'itemPesanan': '${platNomorCtrl.text.trim().toUpperCase()} ($tipeKendaraan)',
                      'totalBiaya': grandTotal,
                      'catatan': keluhanCtrl.text.trim(),
                    });
                  } catch (e) {
                    debugPrint('Error submit tefa pesanan: $e');
                  }

                  Navigator.pop(ctx);
                  _showSpkPrintDialog(newOrder);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.print_rounded, size: 16),
                label: const Text('Terbitkan SPK & Mulai Servis'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ==========================================
  // DIALOG CETAK SPK / NOTA SERVIS FISIK
  // ==========================================
  void _showSpkPrintDialog(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              const Icon(Icons.receipt_long, color: Color(0xFFFBBF24)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Surat Perintah Kerja (SPK) - ${item['nomorNota']}',
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // KOP BENGKEL TEFA
                Center(
                  child: Column(
                    children: [
                      const Text(
                        'UNIT PRODUKSI & TEFA BENGKEL MOTOR',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Color(0xFF0F172A)),
                      ),
                      const Text(
                        'SMK DHARMA WANITA KROMENGAN • NPSN: 20517748',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF475569)),
                      ),
                      const Text(
                        'Jl. Bangsri RT 01 RW 01 Kromengan, Kab. Malang • WA: 0812-3456-7890',
                        style: TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 6),
                      Container(height: 2, color: Colors.black87),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Nomor SPK: ${item['nomorNota']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    Text('Tanggal: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}', style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pelanggan: ${item['pelanggan']} (${item['telepon']})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text('Kendaraan / Unit: ${item['itemPesanan']}', style: const TextStyle(fontSize: 11, color: Color(0xFF334155))),
                      Text('Keluhan: ${item['keluhan']}', style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
                      Text('Tindakan / Part: ${item['tindakan']}', style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Stall Pit: ${item['stall'] ?? 'Pit 1'}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F766E))),
                    Text(
                      'Total: ${_currencyFormat.format(item['totalBiaya'] ?? 0)}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F766E)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // TTD & QR
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Mekanik Siswa:', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                        const SizedBox(height: 24),
                        Text(item['teknisiSiswa'] ?? 'Siswa TBSM', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Instruktur / QC Guru:', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                        const SizedBox(height: 24),
                        Text(item['pembimbingGuru'] ?? 'Drs. Eko Prasetyo', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Nota SPK dikirim ke antrean cetak printer thermal bengkel.'), backgroundColor: Colors.teal),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F766E), foregroundColor: Colors.white),
            icon: const Icon(Icons.print, size: 16),
            label: const Text('Cetak Nota Thermal Bengkel'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DIALOG SALURKAN KOMISI KE E-WALLET SISWA (TASK 3.3)
  // ==========================================
  void _showSalurkanKomisiDialog() {
    int totalPencairan = 0;
    for (var k in _komisiSiswaList) {
      totalPencairan += (k['nominalKomisi'] as int);
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.send_to_mobile_rounded, color: Color(0xFF059669)),
            SizedBox(width: 8),
            Text('Penyaluran Komisi ke E-Wallet Siswa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Anda akan menyalurkan hak komisi praktikum jasa servis sebesar:',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Insentif Siswa (40%):', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF166534))),
                  Text(
                    _currencyFormat.format(totalPencairan),
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF166534)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Dana akan langsung masuk ke saldo E-Wallet SAS Pay 5 siswa mekanik berprestasi secara otomatis.',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade700, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.white),
                      const SizedBox(width: 8),
                      Text('Berhasil mentransfer ${_currencyFormat.format(totalPencairan)} ke 5 E-Wallet Siswa!'),
                    ],
                  ),
                  backgroundColor: const Color(0xFF059669),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF059669), foregroundColor: Colors.white),
            child: const Text('Konfirmasi & Salurkan Sekarang'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 4: FASILITAS, LIMBAH B3 & KESIAPAN UKK
  // ==========================================
  Widget _buildFasilitasUkkTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ResponsiveContainer(
            maxWidth: 1000,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F766E), Color(0xFF134E4A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'STANDARISASI SARPRAS & KESELAMATAN BENGKEL',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Audit kesiapan fasilitas praktik motor, neraca limbah B3 oli bekas, dan instrumen kelayakan UKK Mandiri LSP-P1.',
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 4 Kartu Metrik Sarpras & K3
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricMiniCard(
                        'Motor Praktik',
                        '8 Unit',
                        'Injeksi PGM-FI',
                        Icons.two_wheeler,
                        const Color(0xFF0284C7),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricMiniCard(
                        'Bike Lift Hidrolik',
                        '4 Pit',
                        '100% Terkalibrasi',
                        Icons.hardware,
                        const Color(0xFF059669),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricMiniCard(
                        'Limbah B3 (Oli)',
                        '145 Liter',
                        'Kapasitas 200 L',
                        Icons.delete_sweep_rounded,
                        const Color(0xFFD97706),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricMiniCard(
                        'Kesiapan UKK',
                        '100% Siap',
                        '72 Siswa Terverifikasi',
                        Icons.fact_check,
                        const Color(0xFF7C3AED),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // BAGIAN 1: DAFTAR MOTOR PRAKTIK & CHECKLIST HARIAN PRA-KBM
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.motorcycle, color: Color(0xFF0F766E), size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Kesiapan Unit Sepeda Motor Praktik Siswa',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF86EFAC)),
                      ),
                      child: const Text('8 Unit Siap Praktikum', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF16A34A))),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildUnitMotorGrid(),

                const SizedBox(height: 24),

                // BAGIAN 2: LOG & NERACA PENGELOLAAN LIMBAH B3
                Row(
                  children: const [
                    Icon(Icons.recycling_rounded, color: Color(0xFFD97706), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Neraca & SOP Penanganan Limbah B3 Bengkel TSM',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildLimbahB3Section(),

                const SizedBox(height: 24),

                // BAGIAN 3: KESIAPAN UJI KOMPETENSI KEAHLIAN (UKK) TBSM
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.assignment_turned_in_rounded, color: Color(0xFF7C3AED), size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Instrumen Uji Kompetensi Keahlian (UKK) Otomotif 2026',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF5FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD8B4FE)),
                      ),
                      child: const Text('Penguji: DUDI PT MPM Honda', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF7C3AED))),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildUkkSection(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricMiniCard(String title, String value, String sub, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _buildUnitMotorGrid() {
    final motorList = [
      {'nama': 'Honda Vario 160 eSP+', 'nopol': 'N 4120 XX', 'tahun': '2023', 'status': 'Sangat Baik', 'kondisi': 'Oli Mesin Baru, Rem ABS Normal, Diagnostic Scanner 0 DTC', 'pit': 'Pit 1 (Tune-Up)'},
      {'nama': 'Honda Beat FI eSP', 'nopol': 'N 5831 YY', 'tahun': '2022', 'status': 'Siap KBM', 'kondisi': 'CVT Servis Terjadwal, Roller Normal, Tegangan Aki 12.6V', 'pit': 'Pit 2 (CVT & Transmisi)'},
      {'nama': 'Honda CRF 150L', 'nopol': 'N 2914 ZZ', 'tahun': '2021', 'status': 'Siap KBM', 'kondisi': 'Suspensi Upside Down Normal, Throttle Body Bersih, Kompresi 9.5:1', 'pit': 'Pit 3 (Chasis & Mesin)'},
      {'nama': 'Honda Supra X 125 FI', 'nopol': 'N 6302 AA', 'tahun': '2020', 'status': 'Kalibrasi', 'kondisi': 'Sistem Injeksi PGM-FI, Penggantian Filter Udara, Rantai Baru', 'pit': 'Pit 4 (Overhaul)'},
    ];

    return Column(
      children: motorList.map((m) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F766E).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.two_wheeler, color: Color(0xFF0F766E), size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(m['nama']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(m['status']!, style: const TextStyle(color: Color(0xFF166534), fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('${m['nopol']} • Tahun ${m['tahun']} • Lokasi: ${m['pit']}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.check_circle_outline, color: Color(0xFF16A34A), size: 14),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(m['kondisi']!, style: const TextStyle(fontSize: 11, color: Color(0xFF334155))),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLimbahB3Section() {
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Kapasitas Penampungan Drum Oli Bekas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text('Penyimpanan tertutup berizin sesuai standar AMDAL & LH', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
              const Text('145 L / 200 L (72.5%)', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFD97706), fontSize: 13)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: 0.725,
              minHeight: 10,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFD97706)),
            ),
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildB3Item('Aki / Baterai Bekas', '4 Unit Terisolasi', 'Bak asam baterai tertutup', Icons.battery_charging_full),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildB3Item('Kain Majun & Filter Oli', '2 Wadah Tertutup', 'Kotak limbah mudah terbakar', Icons.inventory),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildB3Item('Jadwal Angkut Rekanan', '18 Oktober 2026', 'PT Limbah Berizin Resmi', Icons.local_shipping),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildB3Item(String title, String val, String desc, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFD97706), size: 18),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
          const SizedBox(height: 2),
          Text(val, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
          const SizedBox(height: 2),
          Text(desc, style: const TextStyle(fontSize: 9, color: Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _buildUkkSection() {
    final skemaUkk = [
      {
        'kode': 'SKM-01',
        'judul': 'Tune-Up Mesin & Analisis Emisi Gas Buang',
        'durasi': '90 Menit',
        'sarpras': 'HIDS Scanner, Multitester, Gas Analyzer, Kunci Ring Pas & Torsi',
        'status': '100% Siap',
      },
      {
        'kode': 'SKM-02',
        'judul': 'Overhaul & Pemeriksaan CVT Sepeda Motor Matic',
        'durasi': '60 Menit',
        'sarpras': 'Flywheel Holder, Kunci Mur Pulley 39-41mm, Jangka Sorong, Micrometer',
        'status': '100% Siap',
      },
      {
        'kode': 'SKM-03',
        'judul': 'Diagnosa Kelistrikan Body, Starter & Sistem Pengisian',
        'durasi': '45 Menit',
        'sarpras': 'Wiring Harness Board, Battery Tester, Peak Voltage Adaptor',
        'status': '100% Siap',
      },
      {
        'kode': 'SKM-04',
        'judul': 'Perawatan & Penyetelan Sistem Rem Cakram & Tromol',
        'durasi': '45 Menit',
        'sarpras': 'Dial Indicator, Brake Fluid Tester, Kunci Nipple Rem',
        'status': '100% Siap',
      },
    ];

    return Column(
      children: skemaUkk.map((s) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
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
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C3AED).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(s['kode']!, style: const TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                      const SizedBox(width: 8),
                      Text(s['judul']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(s['status']!, style: const TextStyle(color: Color(0xFF166534), fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 13, color: Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Text('Alokasi Waktu: ${s['durasi']}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                  const SizedBox(width: 16),
                  const Icon(Icons.build_outlined, size: 13, color: Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text('Alat: ${s['sarpras']}', style: const TextStyle(fontSize: 11, color: Color(0xFF334155)), overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
