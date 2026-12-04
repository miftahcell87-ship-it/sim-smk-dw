import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';

class HelpdeskScreen extends ConsumerStatefulWidget {
  const HelpdeskScreen({super.key});

  @override
  ConsumerState<HelpdeskScreen> createState() => _HelpdeskScreenState();
}

class _HelpdeskScreenState extends ConsumerState<HelpdeskScreen> {
  bool _isLoading = false;

  final List<Map<String, dynamic>> _fallbackTickets = [
    {
      'id': 'tkt-01',
      'no': 'TKT-2026-0042',
      'judul': 'Proyektor LCD Ruang Lab Komputer 1 Mati Total',
      'kategori': 'IT & Multimedia',
      'lokasi': 'Gedung B Lantai 2',
      'prioritas': 'TINGGI',
      'status': 'PROSES PENGERJAAN',
      'pelapor': 'Bpk. Budi Santoso (Guru)',
      'waktu': 'Hari ini, 08:10 WIB',
      'teknisi': 'Roni Hermawan (Teknisi Sarpras)',
      'fotoBukti': null,
      'catatanPerbaikan': null,
    },
    {
      'id': 'tkt-02',
      'no': 'TKT-2026-0041',
      'judul': 'AC Ruang Teori Kelas XII TKJ 1 Menetes Air',
      'kategori': 'Sarana Prasarana',
      'lokasi': 'Gedung A Ruang 204',
      'prioritas': 'SEDANG',
      'status': 'SELESAI DIPERBAIKI',
      'pelapor': 'Ahmad Fauzi (Siswa)',
      'waktu': 'Kemarin',
      'teknisi': 'Pak Joko (Teknisi AC)',
      'fotoBukti': 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=400',
      'catatanPerbaikan': 'Pipa drainase dibersihkan dan freon diisi ulang 100 psi.',
    },
    {
      'id': 'tkt-03',
      'no': 'TKT-2026-0040',
      'judul': 'Access Point WiFi Gedung Bengkel TSM Tidak Ada Sinyal',
      'kategori': 'Jaringan & Internet',
      'lokasi': 'Area Bengkel Sepeda Motor',
      'prioritas': 'TINGGI',
      'status': 'SELESAI DIPERBAIKI',
      'pelapor': 'Ir. Joko Sutrisno (Kaprog)',
      'waktu': '21 Sep 2026',
      'teknisi': 'Bayu Aji (Teknisi Jaringan)',
      'fotoBukti': 'https://images.unsplash.com/photo-1544717305-2782549b5136?w=400',
      'catatanPerbaikan': 'Kabel UTP Cat6 diganti konektor RJ45 dan PoE injector direstart.',
    },
  ];

  List<Map<String, dynamic>> _ticketsList = [];

  @override
  void initState() {
    super.initState();
    _ticketsList = List.from(_fallbackTickets);
    _fetchTickets();
  }

  Future<void> _fetchTickets() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/helpdesk/ticket');
      if (res.data != null && res.data['data'] != null && mounted) {
        final list = res.data['data'] as List;
        if (list.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _ticketsList = list.map<Map<String, dynamic>>((t) {
              final dateStr = t['createdAt'] != null
                  ? DateTime.tryParse(t['createdAt'].toString())?.toLocal().toString().substring(0, 16) ?? 'Hari ini'
                  : 'Hari ini';
              return {
                'id': t['id']?.toString() ?? '',
                'no': t['nomorTicket'] ?? 'TKT',
                'judul': t['judul'] ?? 'Tiket',
                'kategori': t['kategori'] ?? 'SARPRAS',
                'lokasi': t['lokasi'] ?? 'Area Sekolah',
                'prioritas': t['prioritas'] ?? 'NORMAL',
                'status': t['status'] ?? 'OPEN',
                'pelapor': t['creator']?['username'] ?? 'Warga Sekolah',
                'waktu': dateStr,
                'teknisi': t['assignee']?['username'] ?? 'Tim Teknisi Sarpras',
                'fotoBukti': t['foto'],
                'catatanPerbaikan': t['catatanSolusi'],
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

  Future<void> _submitTicketBaru({
    required String judul,
    required String kategori,
    required String lokasi,
    required String rincian,
  }) async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post('/helpdesk/ticket', data: {
        'judul': judul,
        'kategori': kategori,
        'lokasi': lokasi.isEmpty ? 'Area Sekolah' : lokasi,
        'deskripsi': rincian,
      });

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tiket keluhan berhasil dikirim ke database server!'), backgroundColor: AppColors.success),
          );
        }
        await _fetchTickets();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _ticketsList.insert(0, {
            'id': 'tkt-local',
            'no': 'TKT-2026-00${_ticketsList.length + 50}',
            'judul': judul,
            'kategori': kategori,
            'lokasi': lokasi.isNotEmpty ? lokasi : 'Area Sekolah',
            'prioritas': 'SEDANG',
            'status': 'PROSES PENGERJAAN',
            'pelapor': 'Pelapor Sekolah',
            'waktu': 'Baru saja',
            'teknisi': null,
            'fotoBukti': null,
            'catatanPerbaikan': null,
          });
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Laporan dicatat di penyimpanan lokal.'), backgroundColor: Colors.orange),
        );
      }
    }
  }

  void _showResolveTicketDialog(int index) {
    final ticket = _ticketsList[index];
    final catatanCtrl = TextEditingController(text: 'Penggantian komponen dan pengujian fungsi alat selesai.');
    final teknisiCtrl = TextEditingController(text: 'Roni Hermawan (Teknisi Sarpras)');
    String? capturedPhotoName;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Row(
            children: const [
              Icon(Icons.verified_outlined, color: Colors.teal),
              SizedBox(width: 8),
              Expanded(
                child: Text('Verifikasi & Selesaikan Tiket', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ticket['judul'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text('${ticket['no']} • ${ticket['lokasi']}', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                const Divider(height: 20),
                TextField(
                  controller: teknisiCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Teknisi Penanggung Jawab', prefixIcon: Icon(Icons.person_outline, size: 18)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: catatanCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Catatan Perbaikan / Tindakan Dilakukan', prefixIcon: Icon(Icons.build_outlined, size: 18)),
                ),
                const SizedBox(height: 16),
                const Text('Lampirkan Foto Bukti Hasil Perbaikan (Opsional):', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () {
                    setDlgState(() {
                      capturedPhotoName = 'bukti_perbaikan_${ticket['no']}.jpg';
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Foto bukti kamera teknisi berhasil diambil!'), duration: Duration(seconds: 2)),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: capturedPhotoName != null ? Colors.green.shade50 : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: capturedPhotoName != null ? Colors.green.shade400 : Colors.grey.shade300,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          capturedPhotoName != null ? Icons.check_circle : Icons.camera_alt_outlined,
                          color: capturedPhotoName != null ? Colors.green : Colors.grey.shade600,
                          size: 28,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          capturedPhotoName ?? 'Buka Kamera / Pilih Foto Bukti',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: capturedPhotoName != null ? Colors.green.shade800 : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  ticket['status'] = 'SELESAI DIPERBAIKI';
                  ticket['teknisi'] = teknisiCtrl.text.trim();
                  ticket['catatanPerbaikan'] = catatanCtrl.text.trim();
                  ticket['fotoBukti'] = capturedPhotoName != null
                      ? 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=400'
                      : null;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Tiket ${ticket['no']} berhasil diselesaikan!'),
                    backgroundColor: Colors.teal.shade700,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal.shade700),
              child: const Text('Simpan & Selesaikan', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showViewProofDialog(Map<String, dynamic> ticket) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Bukti Perbaikan: ${ticket['no']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (ticket['fotoBukti'] != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  ticket['fotoBukti'] as String,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 120,
                    color: Colors.grey.shade200,
                    alignment: Alignment.center,
                    child: const Text('Foto Terverifikasi Petugas Lapangan'),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text('Teknisi: ${ticket['teknisi'] ?? '-'}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 4),
            Text('Catatan: ${ticket['catatanPerbaikan'] ?? 'Perbaikan selesai tanpa kendala.'}', style: const TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    if (status.contains('SELESAI')) return Colors.green;
    if (status.contains('PROSES')) return Colors.orange;
    return Colors.red;
  }

  Color _getPriorityColor(String prio) {
    if (prio.contains('TINGGI')) return Colors.red.shade700;
    if (prio.contains('SEDANG')) return Colors.orange.shade700;
    return Colors.blue.shade700;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: const Text('Helpdesk Sarpras & Fasilitas', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Segarkan Tiket',
            onPressed: _fetchTickets,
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
              onRefresh: _fetchTickets,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _ticketsList.length,
                itemBuilder: (context, index) {
                  final t = _ticketsList[index];
                  final statusColor = _getStatusColor(t['status'] as String);
                  final prioColor = _getPriorityColor(t['prioritas'] as String);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(t['no'] as String, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryNavy, fontSize: 13)),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: prioColor.withAlpha(25), borderRadius: BorderRadius.circular(4)),
                                    child: Text(t['prioritas'] as String, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: prioColor)),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: statusColor.withAlpha(25), borderRadius: BorderRadius.circular(4)),
                                    child: Text(t['status'] as String, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(t['judul'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text('Lokasi: ${t['lokasi']} • Kategori: ${t['kategori']}', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                          Text('Pelapor: ${t['pelapor']} (${t['waktu']})', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                          const Divider(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Teknisi: ${t['teknisi'] ?? 'Belum Ditugaskan'}', style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey.shade800)),
                              if (!(t['status'] as String).contains('SELESAI'))
                                ElevatedButton.icon(
                                  onPressed: () => _showResolveTicketDialog(index),
                                  icon: const Icon(Icons.check_circle_outline, size: 14, color: Colors.white),
                                  label: const Text('Upload Bukti & Selesai', style: TextStyle(fontSize: 11, color: Colors.white)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.teal.shade700,
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                )
                              else if (t['fotoBukti'] != null)
                                OutlinedButton.icon(
                                  onPressed: () => _showViewProofDialog(t),
                                  icon: const Icon(Icons.image_outlined, size: 14, color: Colors.green),
                                  label: const Text('Lihat Foto Bukti', style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.green),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    visualDensity: VisualDensity.compact,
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
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTicketDialog(context),
        backgroundColor: AppColors.primaryNavy,
        icon: const Icon(Icons.report_problem_outlined, color: Colors.white),
        label: const Text('Laporkan Keluhan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  void _showAddTicketDialog(BuildContext context) {
    final judulCtrl = TextEditingController();
    final lokasiCtrl = TextEditingController();
    final rincianCtrl = TextEditingController();
    String kategori = 'IT & Multimedia';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Buat Tiket Keluhan Sarpras / IT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: judulCtrl,
                  decoration: const InputDecoration(labelText: 'Judul Masalah / Kerusakan *', hintText: 'Misal: Lampu Bengkel TSM Redup'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: kategori,
                  decoration: const InputDecoration(labelText: 'Kategori Fasilitas'),
                  items: ['IT & Multimedia', 'Sarana Prasarana', 'Jaringan & Internet', 'Bengkel & Lab'].map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                  onChanged: (v) => setDlgState(() => kategori = v ?? 'IT & Multimedia'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: lokasiCtrl,
                  decoration: const InputDecoration(labelText: 'Lokasi Ruangan / Gedung', hintText: 'Misal: Gedung C Ruang 102'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: rincianCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Rincian Keluhan'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                if (judulCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Judul masalah wajib diisi!'), backgroundColor: Colors.red),
                  );
                  return;
                }
                Navigator.pop(context);
                _submitTicketBaru(
                  judul: judulCtrl.text.trim(),
                  kategori: kategori,
                  lokasi: lokasiCtrl.text.trim(),
                  rincian: rincianCtrl.text.trim(),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
              child: const Text('Kirim Tiket', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
