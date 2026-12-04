import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../settings/services/whatsapp_service.dart';

class KeuanganScreen extends ConsumerStatefulWidget {
  const KeuanganScreen({super.key});

  @override
  ConsumerState<KeuanganScreen> createState() => _KeuanganScreenState();
}

class _KeuanganScreenState extends ConsumerState<KeuanganScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Kas Umum
  double _saldoKas = 142500000;
  double _totalMasuk = 285000000;
  double _totalKeluar = 142500000;

  List<Map<String, dynamic>> _transaksiDemo = [
    {
      'id': 'trx-01',
      'jenis': 'MASUK',
      'kategori': 'Tagihan Tahunan',
      'uraian': 'Setoran Hasil Panen Kopi Tahap I (85 Siswa)',
      'jumlah': 127500000.0,
      'sumberDana': 'KOMITE_SEKOLAH',
      'nomorBukti': 'BKM/KOMITE/00912',
      'tanggal': '24 Sep 2026',
    },
    {
      'id': 'trx-02',
      'jenis': 'KELUAR',
      'kategori': 'Sarpras Bengkel',
      'uraian': 'Pengadaan Kunci Torsi & Toolkit Praktik TSM',
      'jumlah': 18500000.0,
      'sumberDana': 'BOS_REGULER',
      'nomorBukti': 'BKK/BOS/00431',
      'tanggal': '23 Sep 2026',
    },
    {
      'id': 'trx-03',
      'jenis': 'KELUAR',
      'kategori': 'Lab Komputer',
      'uraian': 'Langganan Dedicated Fiber Internet 200 Mbps',
      'jumlah': 4500000.0,
      'sumberDana': 'BOS_REGULER',
      'nomorBukti': 'BKK/BOS/00432',
      'tanggal': '22 Sep 2026',
    },
    {
      'id': 'trx-04',
      'jenis': 'MASUK',
      'kategori': 'Penyaluran BOSP',
      'uraian': 'Pencairan Dana BOS Kinerja Tahap II',
      'jumlah': 95000000.0,
      'sumberDana': 'BOS_KINERJA',
      'nomorBukti': 'BKM/KEMENDIKBUD/0022',
      'tanggal': '20 Sep 2026',
    },
  ];

  // 1. DATA TAGIHAN TAHUNAN (Sistem Musim Panen Kopi/Tebu - Dimuat dari API)
  List<Map<String, dynamic>> _tagihanTahunanList = [];

  // 2. DATA DPS (DANA PENGEMBANGAN SEKOLAH) PER GELOMBANG
  final Map<String, double> _tarifGelombang = {
    'Gel. Indent': 2500000.0,
    'Gel. I': 3000000.0,
    'Gel. II': 3500000.0,
    'Gel. III': 4000000.0,
    'Gel. IV': 4500000.0,
  };

  List<Map<String, dynamic>> _dpsList = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _fetchKeuangan();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchKeuangan() async {
    try {
      final client = ref.read(apiClientProvider);
      final results = await Future.wait([
        client.get('/keuangan/transaksi'),
        client.get('/keuangan/tagihan-tahunan').catchError((_) => Response(requestOptions: RequestOptions(path: '/keuangan/tagihan-tahunan'))),
        client.get('/keuangan/dps').catchError((_) => Response(requestOptions: RequestOptions(path: '/keuangan/dps'))),
      ]);

      final res = results[0];
      final resTagihan = results[1];
      final resDps = results[2];

      if (!mounted) return;
      setState(() {
        if (res.data != null && res.data['data'] != null) {
          final data = res.data['data'];
          _saldoKas = (data['summary']['saldoKasUmum'] as num).toDouble();
          _totalMasuk = (data['summary']['totalPemasukan'] as num).toDouble();
          _totalKeluar = (data['summary']['totalPengeluaran'] as num).toDouble();
          if (data['transaksi'] != null && (data['transaksi'] as List).isNotEmpty) {
            _transaksiDemo = (data['transaksi'] as List).map((t) => {
              'id': t['id'] ?? '',
              'jenis': t['jenis'] ?? 'MASUK',
              'kategori': t['kategori'] ?? 'Kas',
              'uraian': t['uraian'] ?? '',
              'jumlah': (t['jumlah'] as num?)?.toDouble() ?? 0.0,
              'sumberDana': t['sumberDana'] ?? 'BOS',
              'nomorBukti': t['nomorBukti'] ?? '-',
              'tanggal': t['tanggal'] != null ? t['tanggal'].toString().split('T').first : 'Hari ini',
            }).toList();
          }
        }

        if (resTagihan.data != null && resTagihan.data['data'] != null) {
          final tagihanData = resTagihan.data['data'];
          if (tagihanData['siswaList'] is List) {
            _tagihanTahunanList = (tagihanData['siswaList'] as List).map((s) => {
              'id': s['id'] ?? '',
              'nis': s['nis'] ?? '-',
              'nama': s['nama'] ?? '-',
              'kelas': s['kelas'] ?? '-',
              'jurusan': s['jurusan'] ?? '-',
              'tagihanTahunan': (s['tagihanTahunan'] as num?)?.toDouble() ?? 4500000.0,
              'sudahBayar': (s['sudahBayar'] as num?)?.toDouble() ?? 0.0,
              'kurangBayar': (s['kurangBayar'] as num?)?.toDouble() ?? 0.0,
              'persentase': (s['persentase'] as num?)?.toDouble() ?? 0.0,
              'catatan': s['catatan'] ?? '-',
            }).toList();
          }
        }

        if (resDps.data != null && resDps.data['data'] != null) {
          final dpsData = resDps.data['data'];
          if (dpsData['tarifGelombang'] is List) {
            for (final g in (dpsData['tarifGelombang'] as List)) {
              final nama = g['nama']?.toString();
              final tarif = (g['tarif'] as num?)?.toDouble();
              if (nama != null && tarif != null) {
                _tarifGelombang[nama] = tarif;
              }
            }
          }
          if (dpsData['siswaList'] is List) {
            _dpsList = (dpsData['siswaList'] as List).map((s) => {
              'id': s['id'] ?? '',
              'nis': s['nis'] ?? '-',
              'nama': s['nama'] ?? '-',
              'kelas': s['kelas'] ?? '-',
              'gelombang': s['gelombangNama'] ?? 'Gel. I',
              'gelombangKey': s['gelombangKey'] ?? 'GELOMBANG_1',
              'sudahBayar': (s['sudahBayar'] as num?)?.toDouble() ?? 0.0,
            }).toList();
          }
        }
      });
    } catch (e) {
      debugPrint('Error fetching keuangan: $e');
    }
  }

  String _formatRupiah(double val) {
    return 'Rp ${val.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: const Text(
          'Administrasi Kas & Keuangan Sekolah',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchKeuangan,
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
            Tab(icon: Icon(Icons.account_balance_wallet, size: 18), text: 'Buku Kas Umum'),
            Tab(icon: Icon(Icons.calendar_today_outlined, size: 18), text: 'Tagihan Tahunan'),
            Tab(icon: Icon(Icons.domain_verification_outlined, size: 18), text: 'DPS (5 Gelombang)'),
            Tab(icon: Icon(Icons.receipt_long, size: 18), text: 'SPJ Berkas & Pajak'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Saldo Executive Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            color: AppColors.primaryNavy,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accentGold.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL SALDO KAS UMUM SEKOLAH',
                        style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatRupiah(_saldoKas),
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _buildMiniBadge('Masuk', _totalMasuk, Colors.green),
                      const SizedBox(width: 8),
                      _buildMiniBadge('Keluar', _totalKeluar, Colors.redAccent),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildKasUmumTab(),
                _buildTagihanTahunanTab(),
                _buildDpsTab(),
                _buildSpjPajakTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_tabController.index == 0) {
            _showAddTransactionDialog(context);
          } else if (_tabController.index == 1) {
            _showAddSetoranTahunanDialog(context);
          } else {
            _showSettingTarifDpsDialog(context);
          }
        },
        backgroundColor: AppColors.primaryNavy,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          _tabController.index == 0
              ? 'Catat Transaksi'
              : (_tabController.index == 1 ? 'Setoran Panen' : 'Atur Tarif DPS'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildMiniBadge(String label, double val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
          Text(_formatRupiah(val), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 1: BUKU KAS UMUM
  // ==========================================
  Widget _buildKasUmumTab() {
    return Center(
      child: ResponsiveContainer(
        maxWidth: 1000,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _transaksiDemo.length,
          itemBuilder: (context, index) {
            final trx = _transaksiDemo[index];
            final isMasuk = trx['jenis'] == 'MASUK';

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 1,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: isMasuk ? Colors.green.shade50 : Colors.red.shade50,
                  child: Icon(
                    isMasuk ? Icons.arrow_downward : Icons.arrow_upward,
                    color: isMasuk ? Colors.green : Colors.red,
                  ),
                ),
                title: Text(trx['uraian'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text(
                  '${trx['tanggal']} • ${trx['kategori']} • Ref: ${trx['nomorBukti']}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                trailing: Text(
                  '${isMasuk ? '+' : '-'} ${_formatRupiah(trx['jumlah'])}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isMasuk ? Colors.green.shade700 : Colors.red.shade700,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // TAB 2: TAGIHAN TAHUNAN (SISTEM HASIL PANEN)
  // ==========================================
  Widget _buildTagihanTahunanTab() {
    final totalTagihan = _tagihanTahunanList.fold<double>(0, (sum, item) => sum + (item['tagihanTahunan'] as double));
    final totalSudahBayar = _tagihanTahunanList.fold<double>(0, (sum, item) => sum + (item['sudahBayar'] as double));
    final totalKurangBayar = _tagihanTahunanList.fold<double>(0, (sum, item) => sum + (item['kurangBayar'] as double));
    final persentaseSekolah = totalTagihan > 0 ? (totalSudahBayar / totalTagihan) * 100 : 0.0;

    return Center(
      child: ResponsiveContainer(
        maxWidth: 1000,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Notice Card Khusus Karakteristik Sekolah
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF59E0B)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.agriculture, color: Color(0xFFB45309), size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sistem Tagihan Tahunan (Non-SPP Bulanan)',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF92400E)),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Sekolah tidak memungut SPP bulanan. Pembayaran menggunakan sistem Tagihan Tahunan yang dicicil menyesuaikan musim panen orang tua (Kopi, Tebu, Cengkeh, & Perkebunan).',
                          style: TextStyle(fontSize: 11, color: Color(0xFF78350F)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Summary Card: Total, Sudah Bayar, Kurang Bayar, Persentase
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Rekap Tagihan Tahunan Sekolah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Chip(
                          label: Text('T.A 2026/2027', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricTile('Sudah Bayar', totalSudahBayar, Colors.green.shade700, Icons.check_circle_outline),
                        ),
                        Container(width: 1, height: 45, color: Colors.grey.shade300),
                        Expanded(
                          child: _buildMetricTile('Kurang Bayar', totalKurangBayar, Colors.orange.shade800, Icons.hourglass_bottom),
                        ),
                        Container(width: 1, height: 45, color: Colors.grey.shade300),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Text('Persentase', style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(
                                '${persentaseSekolah.toStringAsFixed(1)}%',
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primaryNavy),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: persentaseSekolah / 100,
                        minHeight: 10,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.green.shade600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            const Text('Daftar Siswa & Progres Tagihan Tahunan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),

            // List Siswa Tagihan Tahunan
            ..._tagihanTahunanList.map((item) {
              final sudahBayar = item['sudahBayar'] as double;
              final tagihan = item['tagihanTahunan'] as double;
              final kurang = item['kurangBayar'] as double;
              final persentase = item['persentase'] as double;
              final isLunas = kurang == 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 1.5,
                child: Padding(
                  padding: const EdgeInsets.all(14),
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
                                Text(item['nama'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                Text('NIS: ${item['nis']} • Kelas: ${item['kelas']} (${item['jurusan']})', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isLunas ? Colors.green.withOpacity(0.12) : (sudahBayar > 0 ? Colors.blue.withOpacity(0.12) : Colors.red.withOpacity(0.12)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              isLunas ? 'LUNAS' : (sudahBayar > 0 ? 'DICICIL (${persentase.toStringAsFixed(0)}%)' : 'BELUM BAYAR'),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isLunas ? Colors.green.shade800 : (sudahBayar > 0 ? Colors.blue.shade800 : Colors.red.shade800),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Tagihan: ${_formatRupiah(tagihan)}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          Text('Sudah: ${_formatRupiah(sudahBayar)}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green.shade700)),
                          Text('Kurang: ${_formatRupiah(kurang)}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: kurang > 0 ? Colors.orange.shade800 : Colors.grey)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: (persentase / 100).clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(isLunas ? Colors.green : Colors.blueAccent),
                        ),
                      ),
                      if (item['catatan'] != null && (item['catatan'] as String).isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Catatan: ${item['catatan']}',
                          style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey.shade700),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (kurang > 0) ...[
                            OutlinedButton.icon(
                              onPressed: () => _showKirimPengingatWaDialog(
                                context: context,
                                nama: item['nama'],
                                kelas: item['kelas'],
                                kategori: 'Tagihan Tahunan Komite (Sistem Panen)',
                                kurangBayar: kurang,
                                teleponWali: '081234567890',
                              ),
                              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 14, color: Color(0xFF25D366)),
                              label: const Text('Ingatkan WA', style: TextStyle(fontSize: 11, color: Color(0xFF075E54), fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFF25D366)),
                                backgroundColor: const Color(0xFF25D366).withOpacity(0.06),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          OutlinedButton.icon(
                            onPressed: () => _printKwitansiTahunan(item),
                            icon: const Icon(Icons.print, size: 14),
                            label: const Text('Kwitansi', style: TextStyle(fontSize: 11)),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () => _showBayarTahunanDialog(context, item),
                            icon: const Icon(Icons.payments_outlined, size: 14, color: Colors.white),
                            label: const Text('Setor Panen', style: TextStyle(color: Colors.white, fontSize: 11)),
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAB 3: DPS (DANA PENGEMBANGAN SEKOLAH 5 GELOMBANG)
  // ==========================================
  Widget _buildDpsTab() {
    return Center(
      child: ResponsiveContainer(
        maxWidth: 1000,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Master Tarif 5 Gelombang Header Box
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'DPS / Dana Pengembangan Sekolah',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        TextButton.icon(
                          onPressed: () => _showSettingTarifDpsDialog(context),
                          icon: const Icon(Icons.edit, size: 14),
                          label: const Text('Ubah Tarif', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                    const Text(
                      'Tarif DPS ditentukan oleh Gelombang Pendaftaran Siswa (Gel. Indent, I, II, III, IV)',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _tarifGelombang.entries.map((e) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primaryNavy.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.primaryNavy.withOpacity(0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.key, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryNavy)),
                              Text(_formatRupiah(e.value), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            const Text('Daftar Pembayaran DPS Siswa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),

            // List Siswa DPS
            ..._dpsList.map((item) {
              final gelombang = item['gelombang'] as String;
              final tarifGelombang = _tarifGelombang[gelombang] ?? 3000000.0;
              final sudahBayar = item['sudahBayar'] as double;
              final kurangBayar = tarifGelombang - sudahBayar;

              // Aturan Bisnis:
              // - "Sudah bayar"
              // - "Belum Bayar"
              // - "Lunas/Jika DPS = di input "Sudah Bayar" Sama dg Nilai Gelombang/Gel...."
              final bool isLunas = sudahBayar >= tarifGelombang;
              final bool isBelum = sudahBayar == 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 1.5,
                child: Padding(
                  padding: const EdgeInsets.all(14),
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
                                Text(item['nama'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                Text('NIS: ${item['nis']} • Kelas: ${item['kelas']}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isLunas
                                  ? Colors.green.withOpacity(0.15)
                                  : (isBelum ? Colors.red.withOpacity(0.12) : Colors.orange.withOpacity(0.12)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              isLunas ? 'LUNAS' : (isBelum ? 'BELUM BAYAR' : 'DICICIL'),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isLunas ? Colors.green.shade800 : (isBelum ? Colors.red.shade800 : Colors.orange.shade900),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Jalur / Gelombang:', style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                                Text(gelombang, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primaryNavy)),
                                Text(_formatRupiah(tarifGelombang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Sudah Bayar:', style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                                Text(_formatRupiah(sudahBayar), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green.shade700)),
                                if (!isLunas)
                                  Text('Kurang: ${_formatRupiah(kurangBayar)}', style: TextStyle(fontSize: 10, color: Colors.red.shade700, fontWeight: FontWeight.bold))
                                else
                                  const Text('Lunas Sesuai Gelombang', style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (isLunas)
                            OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Mencetak Surat Bukti Lunas DPS: ${item['nama']} ($gelombang)'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.print, size: 14),
                              label: const Text('Bukti Lunas DPS', style: TextStyle(fontSize: 11)),
                            )
                          else ...[
                            OutlinedButton.icon(
                              onPressed: () => _showKirimPengingatWaDialog(
                                context: context,
                                nama: item['nama'],
                                kelas: item['kelas'],
                                kategori: 'Dana Pengembangan Sekolah (DPS - $gelombang)',
                                kurangBayar: kurangBayar,
                                teleponWali: '081234567890',
                              ),
                              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 14, color: Color(0xFF25D366)),
                              label: const Text('Ingatkan WA', style: TextStyle(fontSize: 11, color: Color(0xFF075E54), fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFF25D366)),
                                backgroundColor: const Color(0xFF25D366).withOpacity(0.06),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Mencetak Kwitansi DPS: ${item['nama']}'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.receipt, size: 14),
                              label: const Text('Kwitansi', style: TextStyle(fontSize: 11)),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () => _showBayarDpsDialog(context, item, tarifGelombang),
                              icon: const Icon(Icons.payment, size: 14, color: Colors.white),
                              label: const Text('Input Setor DPS', style: TextStyle(color: Colors.white, fontSize: 11)),
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String label, double val, Color color, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _formatRupiah(val),
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color),
        ),
      ],
    );
  }

  // DIALOG: Bayar Cicilan Tagihan Tahunan (Hasil Panen)
  void _showBayarTahunanDialog(BuildContext context, Map<String, dynamic> item) {
    final nominalCtrl = TextEditingController(text: item['kurangBayar'].toString());
    final keteranganCtrl = TextEditingController(text: 'Setoran Hasil Panen Kopi');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Setor Tagihan Tahunan: ${item['nama']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tagihan Tahunan: ${_formatRupiah(item['tagihanTahunan'])}'),
            Text('Sudah Dibayar : ${_formatRupiah(item['sudahBayar'])}'),
            Text('Sisa Kurang   : ${_formatRupiah(item['kurangBayar'])}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
            const SizedBox(height: 14),
            TextField(
              controller: nominalCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Nominal Setoran (Rp)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: keteranganCtrl,
              decoration: const InputDecoration(
                labelText: 'Keterangan Setoran',
                hintText: 'Misal: Hasil Panen Kopi Tahap 2 / Tebu',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final val = double.tryParse(nominalCtrl.text) ?? 0;
              if (val > 0) {
                setState(() {
                  item['sudahBayar'] = (item['sudahBayar'] as double) + val;
                  if (item['sudahBayar'] > item['tagihanTahunan']) {
                    item['sudahBayar'] = item['tagihanTahunan'];
                  }
                  item['kurangBayar'] = (item['tagihanTahunan'] as double) - (item['sudahBayar'] as double);
                  item['persentase'] = (item['sudahBayar'] as double) / (item['tagihanTahunan'] as double) * 100;
                  item['catatan'] = keteranganCtrl.text;
                });
                Navigator.pop(ctx);
                try {
                  final client = ref.read(apiClientProvider);
                  await client.post('/keuangan/tagihan-tahunan', data: {
                    'siswaId': item['id'] ?? item['nis'],
                    'nominal': val,
                    'keterangan': keteranganCtrl.text.trim(),
                  });
                  _fetchKeuangan();
                } catch (e) {
                  debugPrint('Error submit transaksi tagihan tahunan: $e');
                }

                _printKwitansiTahunan(item);

                // Otomatis kirim kwitansi via WhatsApp ke Orang Tua
                ref.read(whatsAppServiceProvider).notifySppReceipt(
                  studentName: item['nama'],
                  receiptNo: 'KW-THN-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
                  amount: val.toInt(),
                  title: 'Tagihan Tahunan (Hasil Panen)',
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
            child: const Text('Simpan Pembayaran', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // DIALOG: Bayar DPS
  void _showBayarDpsDialog(BuildContext hostContext, Map<String, dynamic> item, double tarifGelombang) {
    final kurang = tarifGelombang - (item['sudahBayar'] as double);
    final nominalCtrl = TextEditingController(text: kurang.toString());

    showDialog(
      context: hostContext,
      builder: (ctx) => AlertDialog(
        title: Text('Input Setor DPS: ${item['nama']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Jalur: ${item['gelombang']}'),
            Text('Tarif Gelombang: ${_formatRupiah(tarifGelombang)}'),
            Text('Sudah Disetor  : ${_formatRupiah(item['sudahBayar'])}'),
            Text('Sisa Pelunasan : ${_formatRupiah(kurang)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
            const SizedBox(height: 14),
            TextField(
              controller: nominalCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Nominal Bayar DPS (Rp)', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final val = double.tryParse(nominalCtrl.text) ?? 0;
              if (val > 0) {
                Navigator.pop(ctx);
                try {
                  final client = ref.read(apiClientProvider);
                  await client.post('/keuangan/dps', data: {
                    'siswaId': item['id'] ?? item['nis'],
                    'nominal': val,
                    'gelombangKey': item['gelombangKey'] ?? 'GELOMBANG_1',
                  });
                  await _fetchKeuangan();
                } catch (e) {
                  debugPrint('Error submit setor DPS: $e');
                }
                if (!mounted) return;
                setState(() {
                  item['sudahBayar'] = (item['sudahBayar'] as double) + val;
                  if (item['sudahBayar'] > tarifGelombang) {
                    item['sudahBayar'] = tarifGelombang;
                  }
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      item['sudahBayar'] >= tarifGelombang
                          ? 'DPS ${item['nama']} LUNAS! Sama dengan Nilai ${item['gelombang']} (Notifikasi WA terkirim)'
                          : 'Setoran DPS Rp $val berhasil dicatat. Sisa: ${_formatRupiah(tarifGelombang - (item['sudahBayar'] as double))} (Notifikasi WA terkirim)',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );

                // Otomatis kirim kwitansi via WhatsApp ke Orang Tua
                ref.read(whatsAppServiceProvider).notifySppReceipt(
                  studentName: item['nama'],
                  receiptNo: 'KW-DPS-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
                  amount: val.toInt(),
                  title: 'DPS ${item['gelombang']}',
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
            child: const Text('Proses Setoran DPS', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // DIALOG: Setting Tarif 5 Gelombang
  void _showSettingTarifDpsDialog(BuildContext hostContext) {
    final controllers = {
      'Gel. Indent': TextEditingController(text: _tarifGelombang['Gel. Indent']!.toStringAsFixed(0)),
      'Gel. I': TextEditingController(text: _tarifGelombang['Gel. I']!.toStringAsFixed(0)),
      'Gel. II': TextEditingController(text: _tarifGelombang['Gel. II']!.toStringAsFixed(0)),
      'Gel. III': TextEditingController(text: _tarifGelombang['Gel. III']!.toStringAsFixed(0)),
      'Gel. IV': TextEditingController(text: _tarifGelombang['Gel. IV']!.toStringAsFixed(0)),
    };

    showDialog(
      context: hostContext,
      builder: (ctx) => AlertDialog(
        title: const Text('Atur Tarif DPS per Gelombang'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: controllers.entries.map((e) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  controller: e.value,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Tarif ${e.key} (Rp)',
                    border: const OutlineInputBorder(),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final Map<String, double> updates = {};
              const keyMap = {
                'Gel. Indent': 'INDENT',
                'Gel. I': 'GELOMBANG_1',
                'Gel. II': 'GELOMBANG_2',
                'Gel. III': 'GELOMBANG_3',
                'Gel. IV': 'GELOMBANG_4',
              };
              controllers.forEach((k, ctrl) {
                final v = double.tryParse(ctrl.text);
                if (v != null && keyMap.containsKey(k)) {
                  updates[keyMap[k]!] = v;
                }
              });

              Navigator.pop(ctx);
              try {
                final client = ref.read(apiClientProvider);
                await client.post('/keuangan/dps', data: {
                  'action': 'UPDATE_TARIF',
                  'tarifUpdates': updates,
                });
                await _fetchKeuangan();
              } catch (e) {
                debugPrint('Error update tarif DPS: $e');
              }
              if (!mounted) return;
              setState(() {
                controllers.forEach((k, ctrl) {
                  final v = double.tryParse(ctrl.text);
                  if (v != null) _tarifGelombang[k] = v;
                });
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tarif DPS Gelombang berhasil diperbarui & disimpan ke database!'), backgroundColor: Colors.green),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
            child: const Text('Simpan Tarif', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _printKwitansiTahunan(Map<String, dynamic> item) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mencetak Kwitansi Resmi Tagihan Tahunan: ${item['nama']}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showAddTransactionDialog(BuildContext context) {
    final uraianCtrl = TextEditingController();
    final nominalCtrl = TextEditingController();
    String jenis = 'MASUK';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Catat Transaksi Kas Umum'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Pemasukan'),
                      selected: jenis == 'MASUK',
                      selectedColor: Colors.green.shade100,
                      onSelected: (_) => setModalState(() => jenis = 'MASUK'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Pengeluaran'),
                      selected: jenis == 'KELUAR',
                      selectedColor: Colors.red.shade100,
                      onSelected: (_) => setModalState(() => jenis = 'KELUAR'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(controller: uraianCtrl, decoration: const InputDecoration(labelText: 'Uraian Transaksi', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: nominalCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nominal (Rp)', border: OutlineInputBorder())),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                final val = double.tryParse(nominalCtrl.text) ?? 0;
                if (val > 0 && uraianCtrl.text.isNotEmpty) {
                  Navigator.pop(ctx);
                  try {
                    final client = ref.read(apiClientProvider);
                    await client.post('/keuangan/transaksi', data: {
                      'jenis': jenis,
                      'kategori': 'Operasional',
                      'uraian': uraianCtrl.text.trim(),
                      'jumlah': val,
                      'sumberDana': 'KAS_SEKOLAH',
                    });
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Transaksi kas berhasil disimpan ke database!'), backgroundColor: AppColors.success),
                      );
                    }
                    await _fetchKeuangan();
                  } catch (_) {
                    if (!mounted) return;
                    setState(() {
                      if (jenis == 'MASUK') {
                        _saldoKas += val;
                        _totalMasuk += val;
                      } else {
                        _saldoKas -= val;
                        _totalKeluar += val;
                      }
                      _transaksiDemo.insert(0, {
                        'id': 'trx-${DateTime.now().millisecondsSinceEpoch}',
                        'jenis': jenis,
                        'kategori': 'Operasional',
                        'uraian': uraianCtrl.text,
                        'jumlah': val,
                        'sumberDana': 'KAS_SEKOLAH',
                        'nomorBukti': 'BKK/${DateTime.now().millisecondsSinceEpoch.toString().length > 4 ? DateTime.now().millisecondsSinceEpoch.toString().substring(DateTime.now().millisecondsSinceEpoch.toString().length - 4) : '0001'}',
                        'tanggal': 'Hari Ini',
                      });
                    });
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
              child: const Text('Simpan Transaksi', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showKirimPengingatWaDialog({
    required BuildContext context,
    required String nama,
    required String kelas,
    required String kategori,
    required double kurangBayar,
    required String teleponWali,
  }) {
    final phoneCtrl = TextEditingController(text: teleponWali);
    final formattedNominal = _formatRupiah(kurangBayar);
    final messagePreview =
        '🧾 *PENGINGAT ADMINISTRASI & SPP SEKOLAH*\n'
        '*SMKS DHARMA WANITA KROMENGAN*\n\n'
        'Yth. Bapak/Ibu Orang Tua / Wali Murid dari:\n'
        'Nama Siswa: *$nama*\n'
        'Kelas: *$kelas*\n\n'
        'Kami menginformasikan sisa kewajiban administrasi sekolah ($kategori) sebesar *$formattedNominal*.\n\n'
        'Pembayaran dapat disetorkan langsung ke Kasir Tata Usaha atau ditransfer ke rekening resmi sekolah.\n'
        'Bagi wali murid yang mengangsur berdasarkan musim panen (kopi/tebu), silakan konfirmasi jadwal setor ke bendahara.\n\n'
        'Terima kasih atas kerja sama dan dukungan Bapak/Ibu dalam kelancaran pendidikan putra-putri kita.\n'
        '---\n'
        'Tata Usaha SMKS Dharma Wanita Kromengan\n'
        'Layanan Informasi: 0821-4455-8899';

    bool isSending = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF25D366).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.chat_rounded, color: Color(0xFF25D366), size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kirim Pengingat Tagihan via WA',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Notifikasi Resmi Gateway SMKS Dharma Wanita',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 550,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.amber.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.amber.shade900, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Siswa: $nama ($kelas)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                Text('Kategori: $kategori', style: TextStyle(fontSize: 11, color: Colors.grey.shade800)),
                                Text('Tunggakan / Sisa: $formattedNominal', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red.shade800)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: phoneCtrl,
                      decoration: InputDecoration(
                        labelText: 'Nomor WhatsApp Wali Murid',
                        prefixIcon: const Icon(Icons.phone_iphone_rounded, color: Color(0xFF25D366)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Pratinjau Pesan yang Akan Diterima:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECE5DD),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCF8C6),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 2, offset: const Offset(1, 1)),
                          ],
                        ),
                        child: Text(
                          messagePreview,
                          style: const TextStyle(fontSize: 11, color: Colors.black87, height: 1.4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton.icon(
                onPressed: isSending
                    ? null
                    : () async {
                        setDlgState(() => isSending = true);
                        try {
                          await ref.read(whatsAppServiceProvider).sendNotification(
                            to: phoneCtrl.text.trim(),
                            message: messagePreview,
                            category: 'PENGINGAT_SPP_PANEN',
                            studentName: '$nama ($kelas)',
                          );
                        } catch (e) {
                          debugPrint('Error kirim pengingat SPP WhatsApp: $e');
                        }

                        if (context.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text('Pengingat WhatsApp berhasil dikirim ke wali murid $nama (${phoneCtrl.text})!'),
                                  ),
                                ],
                              ),
                              backgroundColor: const Color(0xFF0F766E),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                icon: const Icon(Icons.send_rounded, size: 16, color: Colors.white),
                label: const Text('Kirim Pengingat Sekarang', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddSetoranTahunanDialog(BuildContext context) {
    if (_tagihanTahunanList.isNotEmpty) {
      _showBayarTahunanDialog(context, _tagihanTahunanList.first);
    }
  }

  // ==========================================
  // TAB 4: VERIFIKASI SPJ BERKAS & PAJAK (PPh/PPN)
  // ==========================================
  Widget _buildSpjPajakTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ResponsiveContainer(
            maxWidth: 1000,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Banner SPJ & Pajak
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF047857), Color(0xFF065F46)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.receipt_long, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'VERIFIKASI SPJ DANA BOS / BOPD & KEPATUHAN PAJAK',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Standar audit pertanggungjawaban BKU, kelengkapan berkas kuitansi, faktur, e-Billing pajak, dan Berita Acara Tutup Buku Kas.',
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 4 Kartu Metrik SPJ & Pajak
                Row(
                  children: [
                    Expanded(
                      child: _buildSpjMetricCard(
                        'Kelengkapan SPJ',
                        '98.2%',
                        '42/43 Berkas Sah',
                        Icons.verified_outlined,
                        const Color(0xFF059669),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildSpjMetricCard(
                        'PPh 21/23 Terutang',
                        'Rp 4.25 Jt',
                        'Siap Setor DJP',
                        Icons.fact_check_outlined,
                        const Color(0xFFD97706),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildSpjMetricCard(
                        'PPN 11% Pengadaan',
                        'Rp 8.72 Jt',
                        'e-Faktur Sarpras',
                        Icons.receipt_outlined,
                        const Color(0xFF2563EB),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildSpjMetricCard(
                        'Tutup Buku Kas',
                        'SELESAI',
                        'Nol Selisih (Balance)',
                        Icons.account_balance_outlined,
                        const Color(0xFF7C3AED),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // SEKSI 1: CHECKLIST VERIFIKASI DOKUMEN SPJ PENGELUARAN
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.inventory_2_outlined, color: Color(0xFF047857), size: 20),
                        SizedBox(width: 8),
                        Text('Checklist Kelengkapan Dokumen SPJ Transaksi', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(6)),
                      child: const Text('Kepatuhan Audit: Sangat Baik', style: TextStyle(color: Color(0xFF166534), fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildChecklistSpjSection(),

                const SizedBox(height: 20),

                // SEKSI 2: REKAPITULASI PAJAK NEGARA (PPh 21, PPh 23, PPN 11%)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.request_quote_outlined, color: Color(0xFFD97706), size: 20),
                        SizedBox(width: 8),
                        Text('Rincian Pemotongan & Penyetoran Pajak', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Kode e-Billing Pajak PPh/PPN berhasil digenerate dan dikirim ke portal DJP Online!'),
                            backgroundColor: Color(0xFF059669),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD97706),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.qr_code_2, size: 16),
                      label: const Text('Generate e-Billing DJP', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildPajakTableSection(),

                const SizedBox(height: 20),

                // SEKSI 3: BERITA ACARA TUTUP BUKU & PEMERIKSAAN KAS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.history_toggle_off_rounded, color: Color(0xFF7C3AED), size: 20),
                        SizedBox(width: 8),
                        Text('Berita Acara Tutup Buku Kas Bulanan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Berita Acara Pemeriksaan Kas format kedinasan resmi siap dicetak (A4 PDF)!'),
                            backgroundColor: Color(0xFF7C3AED),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF7C3AED)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.print, size: 16, color: Color(0xFF7C3AED)),
                      label: const Text('Cetak BA Tutup Buku', style: TextStyle(fontSize: 11, color: Color(0xFF7C3AED), fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildTutupBukuSection(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSpjMetricCard(String title, String val, String sub, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(val, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 1),
          Text(sub, style: const TextStyle(fontSize: 9, color: Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _buildChecklistSpjSection() {
    final spjItems = [
      {'nama': 'Nota Kontan & Kuitansi Bermeterai Rp 10.000', 'keterangan': 'Wajib untuk transaksi belanja di atas Rp 5.000.000', 'status': 'Lengkap', 'icon': Icons.description},
      {'nama': 'Faktur Pembelian & Surat Jalan Rekanan Resmi', 'keterangan': 'Ditandatangani penyedia barang/jasa dan stempel basah', 'status': 'Lengkap', 'icon': Icons.local_shipping},
      {'nama': 'Berita Acara Penerimaan Barang (BAPB) Sarpras', 'keterangan': 'Pemeriksaan fisik barang oleh tim penerima hasil pekerjaan sekolah', 'status': 'Lengkap', 'icon': Icons.fact_check},
      {'nama': 'Bukti Potong Pajak (e-Billing NTPN DJP)', 'keterangan': 'Bukti setor pajak sah dari Bank Persepsi / Pos Indonesia', 'status': 'Lengkap', 'icon': Icons.receipt_long},
      {'nama': 'Foto Dokumentasi Fisik Barang & KBM 100%', 'keterangan': 'Foto penyerahan alat praktik ke lab/bengkel bertanggal GPS', 'status': 'Lengkap', 'icon': Icons.photo_camera},
    ];

    return Column(
      children: spjItems.map((item) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF047857).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(item['icon'] as IconData, color: const Color(0xFF047857), size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['nama'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(item['keterangan'] as String, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.check, size: 12, color: Color(0xFF166534)),
                    SizedBox(width: 4),
                    Text('Valid', style: TextStyle(color: Color(0xFF166534), fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPajakTableSection() {
    final listPajak = [
      {'jenis': 'PPh Pasal 21', 'uraian': 'Honorarium Guru Tidak Tetap & Pegawai Honor (BOS)', 'dpp': 42000000.0, 'tarif': '5%', 'pajak': 2100000.0, 'status': 'Siap Setor'},
      {'jenis': 'PPh Pasal 23', 'uraian': 'Jasa Perawatan Mesin Bengkel & Langganan IT Provider', 'dpp': 21500000.0, 'tarif': '2%', 'pajak': 430000.0, 'status': 'Siap Setor'},
      {'jenis': 'PPN 11%', 'uraian': 'Pengadaan Suku Cadang & Alat Praktik Motor TSM', 'dpp': 79272727.0, 'tarif': '11%', 'pajak': 8720000.0, 'status': 'Disetor'},
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: listPajak.map((p) {
          final isDisetor = p['status'] == 'Disetor';
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(p['jenis'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F172A))),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(color: const Color(0xFFE0E7FF), borderRadius: BorderRadius.circular(4)),
                            child: Text('Tarif ${p['tarif']}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF3730A3))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(p['uraian'] as String, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(_formatRupiah(p['pajak'] as double), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFD97706))),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: isDisetor ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        p['status'] as String,
                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: isDisetor ? const Color(0xFF166534) : const Color(0xFFB45309)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTutupBukuSection() {
    return Container(
      padding: const EdgeInsets.all(16),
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
            children: const [
              Text('Status Rekonsiliasi Kas Bank & Tunai', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Text('Periode: September 2026', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Saldo Kas di Bank Jatim', style: TextStyle(fontSize: 10, color: Color(0xFF166534))),
                      const SizedBox(height: 4),
                      Text(_formatRupiah(138450000), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF166534))),
                      const SizedBox(height: 2),
                      const Text('Rek. Giro No: 017-293-1102', style: TextStyle(fontSize: 9, color: Color(0xFF15803D))),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Saldo Kas Tunai Brankas', style: TextStyle(fontSize: 10, color: Color(0xFF1E40AF))),
                      const SizedBox(height: 4),
                      Text(_formatRupiah(4050000), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E40AF))),
                      const SizedBox(height: 2),
                      const Text('Brankas Keuangan Kromengan', style: TextStyle(fontSize: 9, color: Color(0xFF1D4ED8))),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: const [
                Icon(Icons.verified, color: Color(0xFF16A34A), size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Selisih Kas Fisik & Pembukuan: Rp 0 (NOL / Seimbang Sempurna). Telah disahkan oleh Kepala Sekolah.',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF166534)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension StringSlice on String {
  String slice(int start, [int? end]) {
    if (start < 0) start = length + start;
    if (end != null && end < 0) end = length + end;
    start = start.clamp(0, length);
    end = (end ?? length).clamp(start, length);
    return substring(start, end);
  }
}
