import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/universal_downloader.dart';

class PpdbPanitiaTab extends ConsumerStatefulWidget {
  final void Function(String nomorPendaftaran) onPrintPdf;

  const PpdbPanitiaTab({super.key, required this.onPrintPdf});

  @override
  ConsumerState<PpdbPanitiaTab> createState() => _PpdbPanitiaTabState();
}

class _PpdbPanitiaTabState extends ConsumerState<PpdbPanitiaTab> {
  bool _isLoading = true;
  String? _error;
  String _selectedStatus = 'SEMUA';
  final _searchCtrl = TextEditingController();

  Map<String, dynamic> _summary = {
    'total': 0,
    'mendaftar': 0,
    'diterima': 0,
    'cadangan': 0,
    'ditolak': 0,
  };
  List<Map<String, dynamic>> _pendaftarList = [];

  @override
  void initState() {
    super.initState();
    _fetchPendaftar();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchPendaftar() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final client = ref.read(apiClientProvider);
      final q = _searchCtrl.text.trim();
      final res = await client.get('/ppdb/pendaftar', queryParameters: {
        if (_selectedStatus != 'SEMUA') 'status': _selectedStatus,
        if (q.isNotEmpty) 'q': q,
      });
      if (!mounted) return;
      final data = res.data?['data'];
      if (data is Map) {
        setState(() {
          _summary = Map<String, dynamic>.from(data['summary'] ?? _summary);
          _pendaftarList = (data['pendaftar'] as List? ?? [])
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat data pendaftar PPDB: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateStatus(
    Map<String, dynamic> item,
    String nextStatus, {
    bool convertToSiswa = false,
  }) async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.patch('/ppdb/pendaftar', data: {
        'pendaftarId': item['id'],
        'status': nextStatus,
        'convertToSiswa': convertToSiswa,
      });
      if (!mounted) return;
      final account = res.data?['data']?['generatedAccount'];
      final msg = account != null
          ? '✅ ${item['namaLengkap']} DITERIMA & menjadi Siswa! Akun: ${account['username']} / ${account['defaultPassword']}'
          : '✅ Status ${item['namaLengkap']} diperbarui ke $nextStatus';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.success, duration: const Duration(seconds: 4)),
      );
      _fetchPendaftar();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memproses seleksi: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _exportPpdbExcel() async {
    try {
      final secureUrl = await getSecureDownloadUrl('${ApiEndpoints.baseUrl}/excel/export?type=ppdb&format=xlsx');
      await triggerUniversalDownload(secureUrl);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('📥 Mengunduh Rekap Pendaftar PPDB (.xlsx)...'), backgroundColor: AppColors.primary),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal ekspor PPDB: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _fetchPendaftar,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Summary & Export
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0F766E), Color(0xFF0284C7)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Panel Panitia & Seleksi PPDB',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _exportPpdbExcel,
                      icon: const Icon(Icons.download_rounded, size: 16),
                      label: const Text('Ekspor Excel', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF0F766E),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _statPill('Total', '${_summary['total'] ?? 0}', Colors.white24),
                    _statPill('Menunggu', '${_summary['mendaftar'] ?? 0}', Colors.amber.withValues(alpha: 0.3)),
                    _statPill('Diterima', '${_summary['diterima'] ?? 0}', Colors.green.withValues(alpha: 0.35)),
                    _statPill('Ditolak', '${_summary['ditolak'] ?? 0}', Colors.red.withValues(alpha: 0.35)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Search & Filter
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onSubmitted: (_) => _fetchPendaftar(),
                  decoration: InputDecoration(
                    hintText: 'Cari nama, nomor PPDB, NISN, atau asal SMP...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: IconButton(icon: const Icon(Icons.send, size: 18), onPressed: _fetchPendaftar),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['SEMUA', 'MENDAFTAR', 'DITERIMA', 'CADANGAN', 'DITOLAK'].map((st) {
                final selected = _selectedStatus == st;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(st, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: selected ? Colors.white : AppColors.textPrimary)),
                    selected: selected,
                    selectedColor: const Color(0xFF0F766E),
                    onSelected: (_) {
                      setState(() => _selectedStatus = st);
                      _fetchPendaftar();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Center(
              child: Column(
                children: [
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                  TextButton(onPressed: _fetchPendaftar, child: const Text('Coba Lagi')),
                ],
              ),
            )
          else if (_pendaftarList.isEmpty)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: const Column(
                children: [
                  Icon(Icons.inbox_outlined, size: 42, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('Belum ada data pendaftar PPDB pada filter ini.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          else
            ..._pendaftarList.map((p) {
              final st = (p['status'] ?? 'MENDAFTAR').toString();
              final badgeColor = st == 'DITERIMA'
                  ? Colors.green
                  : st == 'DITOLAK'
                      ? Colors.red
                      : st == 'CADANGAN'
                          ? Colors.orange
                          : Colors.blue;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p['nomorPendaftaran']?.toString() ?? '-',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F766E)),
                                ),
                                Text(
                                  p['namaLengkap']?.toString() ?? '-',
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(st, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: badgeColor)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'NISN: ${p['nisn'] ?? '-'} • Asal: ${p['asalSekolah'] ?? '-'} • WA: ${p['telepon'] ?? '-'}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        'Pilihan 1: ${p['programKeahlianPilihan1'] ?? '-'}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (st != 'DITERIMA')
                            ElevatedButton.icon(
                              onPressed: () => _updateStatus(p, 'DITERIMA', convertToSiswa: true),
                              icon: const Icon(Icons.check_circle_outline, size: 15, color: Colors.white),
                              label: const Text('Terima & Jadikan Siswa', style: TextStyle(fontSize: 11, color: Colors.white)),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, visualDensity: VisualDensity.compact),
                            ),
                          if (st != 'CADANGAN')
                            OutlinedButton(
                              onPressed: () => _updateStatus(p, 'CADANGAN'),
                              style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                              child: const Text('Cadangan', style: TextStyle(fontSize: 11)),
                            ),
                          if (st != 'DITOLAK')
                            OutlinedButton(
                              onPressed: () => _updateStatus(p, 'DITOLAK'),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red, visualDensity: VisualDensity.compact),
                              child: const Text('Tolak', style: TextStyle(fontSize: 11)),
                            ),
                          TextButton.icon(
                            onPressed: () => widget.onPrintPdf(p['nomorPendaftaran']?.toString() ?? ''),
                            icon: const Icon(Icons.print_outlined, size: 15),
                            label: const Text('Cetak PDF', style: TextStyle(fontSize: 11)),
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
    );
  }

  Widget _statPill(String label, String count, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text('$label: $count', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}

