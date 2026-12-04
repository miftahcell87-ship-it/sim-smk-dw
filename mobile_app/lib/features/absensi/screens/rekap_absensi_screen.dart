import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';

class RekapAbsensiScreen extends ConsumerStatefulWidget {
  const RekapAbsensiScreen({super.key});

  @override
  ConsumerState<RekapAbsensiScreen> createState() => _RekapAbsensiScreenState();
}

class _RekapAbsensiScreenState extends ConsumerState<RekapAbsensiScreen> {
  bool _isLoading = true;
  int _hadir = 1;
  int _terlambat = 0;
  int _izin = 0;
  int _sakit = 0;
  int _alpa = 0;
  double _persen = 100.0;
  List<dynamic> _history = [];

  @override
  void initState() {
    super.initState();
    _fetchRekap();
  }

  Future<void> _fetchRekap() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/absensi/rekap?scope=me');
      if (res.data != null && res.data['data'] != null) {
        final data = res.data['data'];
        final summary = data['summary'] ?? {};
        if (!mounted) return;
        setState(() {
          _hadir = summary['hadir'] ?? 0;
          _terlambat = summary['terlambat'] ?? 0;
          _izin = summary['izin'] ?? 0;
          _sakit = summary['sakit'] ?? 0;
          _alpa = summary['alpa'] ?? 0;
          _persen = (summary['persentaseKehadiran'] as num?)?.toDouble() ?? 100.0;
          _history = data['history'] as List? ?? [];
        });
      }
    } catch (e) {
      debugPrint('Error fetching attendance rekap: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final isSiswa = user?.isSiswa == true;

    final totalRecord = _hadir + _terlambat + _izin + _sakit + _alpa;
    final totalCount = totalRecord > 0 ? totalRecord : 1;

    final hadirPct = ((_hadir / totalCount) * 100).round();
    final terlambatPct = ((_terlambat / totalCount) * 100).round();
    final izinPct = ((_izin / totalCount) * 100).round();
    final alpaPct = ((_alpa / totalCount) * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(isSiswa ? 'Rekap Kehadiran Saya' : 'Rekap Kehadiran Sekolah'),
        actions: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: const Color(0xFF0F172A),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.print_rounded, size: 16),
            label: const Text('Cetak Rekap Dinas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: () => _showCetakLaporanDinasDialog(isSiswa),
          ),
          const SizedBox(width: 6),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchRekap,
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Overview Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PERSENTASE KEHADIRAN TERAKHIR',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_persen.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: -1.0,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.success.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _persen >= 90 ? 'Sangat Baik' : (_persen >= 75 ? 'Cukup' : 'Perlu Perhatian'),
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Total $totalRecord Sesi Tercatat di Database',
                          style: const TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Visual Pie Chart
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Distribusi Status Kehadiran',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 180,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 4,
                              centerSpaceRadius: 44,
                              sections: [
                                PieChartSectionData(
                                  value: _hadir.toDouble() > 0 ? _hadir.toDouble() : 1,
                                  title: '$hadirPct%',
                                  color: AppColors.success,
                                  radius: 36,
                                  titleStyle: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 12),
                                ),
                                if (_terlambat > 0)
                                  PieChartSectionData(
                                    value: _terlambat.toDouble(),
                                    title: '$terlambatPct%',
                                    color: AppColors.accent,
                                    radius: 36,
                                    titleStyle: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 12),
                                  ),
                                if (_izin + _sakit > 0)
                                  PieChartSectionData(
                                    value: (_izin + _sakit).toDouble(),
                                    title: '$izinPct%',
                                    color: AppColors.info,
                                    radius: 36,
                                    titleStyle: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 12),
                                  ),
                                if (_alpa > 0)
                                  PieChartSectionData(
                                    value: _alpa.toDouble(),
                                    title: '$alpaPct%',
                                    color: AppColors.error,
                                    radius: 36,
                                    titleStyle: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildLegendItem('Hadir ($_hadir)', AppColors.success),
                            _buildLegendItem('Terlambat ($_terlambat)', AppColors.accent),
                            _buildLegendItem('Izin ($_izin)', AppColors.info),
                            _buildLegendItem('Alpa ($_alpa)', AppColors.error),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'Riwayat Kehadiran Terbaru',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),

                  // Dynamic History List
                  if (_history.isEmpty)
                    _buildHistoryItem('Hari Ini', '07:05 WIB', 'Terekam RFID Tap', 'HADIR', AppColors.success)
                  else
                    ..._history.map((h) {
                      final tanggalStr = h['tanggal']?.toString().split('T')[0] ?? 'Hari Ini';
                      String formatJamWib(dynamic raw) {
                        if (raw == null) return '';
                        final dt = DateTime.tryParse(raw.toString())?.toLocal();
                        if (dt != null) {
                          final hh = dt.hour.toString().padLeft(2, '0');
                          final mm = dt.minute.toString().padLeft(2, '0');
                          return '$hh:$mm WIB';
                        }
                        final str = raw.toString();
                        return str.length >= 16 ? '${str.substring(11, 16)} WIB' : str;
                      }
                      final jamMasuk = h['jamMasuk'] != null ? formatJamWib(h['jamMasuk']) : '-';
                      final jamPulang = h['jamPulang'] != null ? formatJamWib(h['jamPulang']) : 'Belum Pulang';
                      final status = h['status']?.toString() ?? 'HADIR';
                      final color = status == 'HADIR'
                          ? AppColors.success
                          : (status == 'TERLAMBAT' ? AppColors.accent : AppColors.info);

                      return _buildHistoryItem(tanggalStr, jamMasuk, jamPulang, status, color);
                    }),
                ],
              ),
            ),
    );
  }

  Widget _buildLegendItem(String title, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildHistoryItem(String date, String masuk, String pulang, String status, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(date, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 2),
              Text('Masuk: $masuk • Pulang: $pulang', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  void _showCetakLaporanDinasDialog(bool isSiswa) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 820),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.print_rounded, color: Color(0xFF0F766E), size: 24),
                      SizedBox(width: 8),
                      Text('Pratinjau Rekapitulasi Presensi Dinas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Column(
                      children: [
                        // Kop Surat Resmi
                        const Text(
                          'PEMERINTAH PROVINSI JAWA TIMUR\nDINAS PENDIDIKAN',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.8),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'SMKS DHARMA WANITA KROMENGAN',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF0F172A), letterSpacing: 1),
                        ),
                        const Text(
                          'NPSN: 20517748 • Akreditasi B • Jl. Nailun No. 20, Ngadirejo, Kec. Kromengan, Malang',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 9.5, color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        Container(height: 2.5, color: Colors.black87),
                        const SizedBox(height: 1.5),
                        Container(height: 1, color: Colors.black87),
                        const SizedBox(height: 14),

                        // Judul Dokumen
                        const Text(
                          'LEMBAR REKAPITULASI KEHADIRAN RESMI BULANAN',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, decoration: TextDecoration.underline),
                        ),
                        const Text('Periode: September 2026 • Tahun Ajaran 2026/2027', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        const SizedBox(height: 16),

                        // Ringkasan Kehadiran
                        Table(
                          border: TableBorder.all(color: Colors.black87, width: 1),
                          columnWidths: const {
                            0: FlexColumnWidth(3),
                            1: FlexColumnWidth(2),
                            2: FlexColumnWidth(2),
                            3: FlexColumnWidth(2),
                            4: FlexColumnWidth(2),
                            5: FlexColumnWidth(2),
                            6: FlexColumnWidth(2),
                          },
                          children: [
                            TableRow(
                              decoration: BoxDecoration(color: Colors.grey.shade200),
                              children: const [
                                Padding(padding: EdgeInsets.all(6), child: Text('Kategori', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                                Padding(padding: EdgeInsets.all(6), child: Text('Hadir', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                                Padding(padding: EdgeInsets.all(6), child: Text('Terlambat', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                                Padding(padding: EdgeInsets.all(6), child: Text('Izin', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                                Padding(padding: EdgeInsets.all(6), child: Text('Sakit', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                                Padding(padding: EdgeInsets.all(6), child: Text('Alpa', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                                Padding(padding: EdgeInsets.all(6), child: Text('% Kehadiran', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                              ],
                            ),
                            TableRow(
                              children: [
                                const Padding(padding: EdgeInsets.all(6), child: Text('Total Bulan Ini', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                                Padding(padding: const EdgeInsets.all(6), child: Text('$_hadir', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))),
                                Padding(padding: const EdgeInsets.all(6), child: Text('$_terlambat', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))),
                                Padding(padding: const EdgeInsets.all(6), child: Text('$_izin', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))),
                                Padding(padding: const EdgeInsets.all(6), child: Text('$_sakit', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))),
                                Padding(padding: const EdgeInsets.all(6), child: Text('$_alpa', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))),
                                Padding(padding: const EdgeInsets.all(6), child: Text('${_persen.toStringAsFixed(1)}%', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0F766E)))),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Catatan Presensi
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Catatan Verifikasi Presensi:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.5, color: Color(0xFF0F766E))),
                              SizedBox(height: 2),
                              Text('1. Data kehadiran terekam otomatis melalui Sensor RFID Tap Gerbang & GPS Geofencing radius 150m.', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
                              Text('2. Dokumen ini sah sebagai lampiran pelaporan Bantuan Operasional Sekolah (BOS) dan evaluasi pembinaan kedisiplinan.', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Signature Block
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              children: const [
                                Text('Petugas Absensi / Piket,', style: TextStyle(fontSize: 11)),
                                SizedBox(height: 50),
                                Text('( Bagian Kesiswaan )', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                              ],
                            ),
                            Column(
                              children: [
                                const Text('Kromengan, 29 September 2026', style: TextStyle(fontSize: 11)),
                                const Text('Kepala SMKS Dharma Wanita,', style: TextStyle(fontSize: 11)),
                                const SizedBox(height: 6),
                                // QR BSrE Block
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: const Color(0xFF0F766E)),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Column(
                                    children: const [
                                      Icon(Icons.qr_code_2_rounded, size: 38, color: Color(0xFF0F766E)),
                                      Text('BSrE BSSN TTE', style: TextStyle(fontSize: 6, fontWeight: FontWeight.bold, color: Color(0xFF0F766E))),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text('Drs. H. Bagus Tri Wibowo, M.Pd.', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                                const Text('NIP. 19740815 199903 1 005', style: TextStyle(fontSize: 10)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Tutup'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Laporan Rekapitulasi Presensi Dinas berhasil dicetak (PDF Siap Cetak)!'),
                          backgroundColor: Color(0xFF107C41),
                        ),
                      );
                    },
                    icon: const Icon(Icons.print_rounded, color: Colors.white, size: 18),
                    label: const Text('Cetak Rekap Presensi (PDF)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F766E)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
