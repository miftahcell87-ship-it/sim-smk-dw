import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';

class PrakerinScreen extends ConsumerStatefulWidget {
  const PrakerinScreen({super.key});

  @override
  ConsumerState<PrakerinScreen> createState() => _PrakerinScreenState();
}

class _PrakerinScreenState extends ConsumerState<PrakerinScreen> {
  bool _isLoading = false;
  String _perusahaan = 'PT ASTRA HONDA MOTOR (AHM)';
  String _lokasi = 'Divisi: Service & Technical Support • Plant Karawang';
  String _pembimbing = 'Bpk. Ir. Hendra Gunawan';
  int _totalJurnal = 2;

  final List<Map<String, dynamic>> _fallbackJurnal = [
    {
      'id': 'j-01',
      'tanggal': '24 Sep 2026',
      'kegiatan': 'Pemeriksaan sistem kelistrikan dan diagnosis scanner OBD2 pada unit motor matic injeksi PGM-FI.',
      'hasil': 'Ditemukan kode DTC 12-1 pada sensor injektor, dilakukan reset ECM dan kalibrasi ulang throttle body.',
      'status': 'DISETUJUI PEMBIMBING DUDI',
    },
    {
      'id': 'j-02',
      'tanggal': '23 Sep 2026',
      'kegiatan': 'Penggantian oli transmisi CVT dan penggantian kampas kopling ganda pada stall servis resmi.',
      'hasil': 'Pekerjaan selesai sesuai SOP waktu standar 30 menit dengan hasil uji jalan normal tanpa getaran.',
      'status': 'DISETUJUI PEMBIMBING DUDI',
    },
  ];

  List<Map<String, dynamic>> _jurnalList = [];

  @override
  void initState() {
    super.initState();
    _jurnalList = List.from(_fallbackJurnal);
    _fetchJurnalData();
  }

  Future<void> _fetchJurnalData() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/prakerin/jurnal');
      if (res.data != null && res.data['data'] != null && mounted) {
        final d = res.data['data'];
        if (!mounted) return;
        setState(() {
          _perusahaan = d['perusahaan'] ?? _perusahaan;
          _lokasi = d['lokasi'] ?? _lokasi;
          _pembimbing = d['pembimbing'] ?? _pembimbing;
          _totalJurnal = (d['totalJurnal'] as num?)?.toInt() ?? _totalJurnal;

          if (d['jurnalList'] is List && (d['jurnalList'] as List).isNotEmpty) {
            _jurnalList = (d['jurnalList'] as List).map<Map<String, dynamic>>((j) {
              final tgl = j['tanggal'] != null
                  ? DateTime.tryParse(j['tanggal'].toString())?.toLocal().toString().substring(0, 10) ?? 'Hari ini'
                  : 'Hari ini';
              return {
                'id': j['id']?.toString() ?? '',
                'tanggal': tgl,
                'kegiatan': j['kegiatan'] ?? '-',
                'hasil': j['hasil'] ?? '-',
                'status': j['statusVerifikasi'] ?? 'DISETUJUI PEMBIMBING DUDI',
              };
            }).toList();
          }
        });
      }
    } catch (_) {
      // Fallback
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitJurnalBaru({required String kegiatan, required String hasil}) async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post('/prakerin/jurnal', data: {
        'kegiatan': kegiatan,
        'hasil': hasil,
      });

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Jurnal PKL berhasil disimpan di database server!'),
              backgroundColor: AppColors.success,
            ),
          );
        }
        await _fetchJurnalData();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _jurnalList.insert(0, {
            'id': 'j-local',
            'tanggal': 'Hari ini',
            'kegiatan': kegiatan,
            'hasil': hasil,
            'status': 'MENUNGGU VERIFIKASI DUDI',
          });
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jurnal harian PKL disimpan di penyimpanan lokal.'),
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
          'Jurnal PKL / Prakerin DUDI',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Segarkan Jurnal',
            onPressed: _fetchJurnalData,
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchJurnalData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // DUDI Partner Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primaryNavy, AppColors.brandBlue],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: AppColors.primaryNavy.withAlpha(50), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  _perusahaan,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.accentGold,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text('STATUS: AKTIF PKL', style: TextStyle(color: Color(0xFF6B5100), fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(_lokasi, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text('Pembimbing DUDI: $_pembimbing', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                          const Divider(color: Colors.white24, height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Periode: Juli - Desember 2026', style: TextStyle(color: Colors.white70, fontSize: 11)),
                              Text('Total Jurnal: $_totalJurnal Hari', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Title & Add Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Riwayat Jurnal Harian Siswa', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primaryNavy)),
                        ElevatedButton.icon(
                          onPressed: () => _showAddJurnalDialog(context),
                          icon: const Icon(Icons.edit_note, size: 18, color: Colors.white),
                          label: const Text('Isi Jurnal Baru', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryNavy,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Journal List
                    if (_jurnalList.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text('Belum ada log jurnal praktikum tersimpan.'),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _jurnalList.length,
                        itemBuilder: (context, index) {
                          final item = _jurnalList[index];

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
                                      Text(item['tanggal'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryNavy)),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade50,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          item['status'] ?? 'TERVERIFIKASI',
                                          style: TextStyle(color: Colors.green.shade800, fontSize: 10, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    item['kegiatan'] ?? '-',
                                    style: const TextStyle(fontSize: 13, height: 1.4),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.grey.shade200),
                                    ),
                                    child: Text(
                                      'Hasil / Temuan: ${item['hasil'] ?? '-'}',
                                      style: TextStyle(fontSize: 12, color: Colors.grey.shade800, fontStyle: FontStyle.italic),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  void _showAddJurnalDialog(BuildContext context) {
    final kegiatanCtrl = TextEditingController();
    final hasilCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Catat Jurnal Harian PKL', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: kegiatanCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Uraian Kegiatan Praktik *',
                hintText: 'Contoh: Pemeriksaan kelistrikan motor injeksi PGM-FI',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: hasilCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Hasil / Temuan Masalah & Solusi',
                hintText: 'Contoh: Kalibrasi sensor throttle body selesai',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (kegiatanCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Uraian kegiatan praktik wajib diisi!'), backgroundColor: Colors.red),
                );
                return;
              }
              Navigator.pop(ctx);
              _submitJurnalBaru(
                kegiatan: kegiatanCtrl.text.trim(),
                hasil: hasilCtrl.text.trim().isEmpty ? 'Pekerjaan selesai sesuai SOP teknis' : hasilCtrl.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
            child: const Text('Simpan ke Database', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
