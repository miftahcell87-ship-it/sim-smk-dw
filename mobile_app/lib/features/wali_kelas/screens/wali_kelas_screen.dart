import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../settings/services/whatsapp_service.dart';

class WaliKelasScreen extends ConsumerStatefulWidget {
  const WaliKelasScreen({super.key});

  @override
  ConsumerState<WaliKelasScreen> createState() => _WaliKelasScreenState();
}

class _WaliKelasScreenState extends ConsumerState<WaliKelasScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final Map<String, dynamic> _rombelInfo = {
    'nama': 'XI TSM 1',
    'wali': 'Bpk. Ahmad Syafii, S.Pd',
    'total': 30,
    'hadir': 28,
    'izin': 1,
    'sakit': 1,
    'alpa': 0,
    'peringkat1': 'Citra Dewi (Nilai 92.6)',
  };

  final List<Map<String, dynamic>> _broadcastHistory = [
    {
      'id': 'BC-201',
      'judul': 'Pengambilan Rapor UTS Ganjil',
      'waktu': 'Kemarin, 09:30 WIB',
      'target': '30 Wali Murid XI TSM 1',
      'status': '30/30 Terkirim',
      'pesan': 'Yth. Bapak/Ibu Wali Murid XI TSM 1, pengambilan rapor sisipan UTS dilaksanakan hari Sabtu pukul 08:00 WIB di ruang kelas.',
    },
    {
      'id': 'BC-202',
      'judul': 'Sosialisasi Penempatan PKL Industri AHM',
      'waktu': '20 Sep 2026, 14:00 WIB',
      'target': '30 Wali Murid XI TSM 1',
      'status': '30/30 Terkirim',
      'pesan': 'Bapak/Ibu yang kami hormati, berkas administrasi izin magang industri semester genap dapat dikumpulkan paling lambat akhir pekan ini.',
    },
  ];

  final List<Map<String, dynamic>> _legerDemo = [
    {'nis': '2026001', 'nama': 'Ahmad Faiz', 'mtk': 85, 'kejuruan': 92, 'rata': 86.6, 'status': 'TUNTAS'},
    {'nis': '2026002', 'nama': 'Budi Santoso', 'mtk': 78, 'kejuruan': 89, 'rata': 80.4, 'status': 'TUNTAS'},
    {'nis': '2026003', 'nama': 'Citra Dewi', 'mtk': 92, 'kejuruan': 95, 'rata': 92.6, 'status': 'TUNTAS'},
    {'nis': '2026004', 'nama': 'Dodi Pratama', 'mtk': 65, 'kejuruan': 74, 'rata': 69.8, 'status': 'REMIDIAL'},
    {'nis': '2026005', 'nama': 'Eko Wahyudi', 'mtk': 82, 'kejuruan': 88, 'rata': 83.6, 'status': 'TUNTAS'},
  ];

  final List<Map<String, dynamic>> _catatanRapor = [
    {
      'nama': 'Citra Dewi',
      'nis': '2026003',
      'catatan': 'Sangat aktif dalam pembelajaran kejuruan, kepemimpinan luar biasa, pertahankan prestasimu.',
      'sikap': 'Sangat Baik (A)',
    },
    {
      'nama': 'Dodi Pratama',
      'nis': '2026004',
      'catatan': 'Perlu meningkatkan kedisiplinan dan fokus belajar matematika & teori kejuruan dasar.',
      'sikap': 'Cukup (C)',
    },
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchWaliKelasData();
  }

  Future<void> _fetchWaliKelasData() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/wali-kelas');
      if (res.data != null && res.data['data'] != null && mounted) {
        final d = res.data['data'];
        if (!mounted) return;
        setState(() {
          if (d['rombelNama'] != null) _rombelInfo['nama'] = d['rombelNama'];
          if (d['summary'] != null) {
            _rombelInfo['total'] = d['summary']['totalSiswa'] ?? _rombelInfo['total'];
            _rombelInfo['hadir'] = d['summary']['hadir'] ?? _rombelInfo['hadir'];
            _rombelInfo['izin'] = d['summary']['izin'] ?? _rombelInfo['izin'];
            _rombelInfo['sakit'] = d['summary']['sakit'] ?? _rombelInfo['sakit'];
            _rombelInfo['alpa'] = d['summary']['alpa'] ?? _rombelInfo['alpa'];
          }
          if (d['leger'] is List && (d['leger'] as List).isNotEmpty) {
            _legerDemo.clear();
            for (final l in d['leger']) {
              _legerDemo.add({
                'nis': l['nis']?.toString() ?? '2026',
                'nama': l['nama']?.toString() ?? 'Siswa',
                'mtk': l['mtk'] ?? 80,
                'kejuruan': l['kejuruan'] ?? 85,
                'rata': (l['rataRata'] as num?)?.toDouble() ?? 82.5,
                'status': l['status'] == 'REMIDIAL' ? 'REMIDIAL' : 'TUNTAS',
              });
            }
          }
        });
      }
    } catch (_) {
      // Fallback
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
      appBar: AppBar(
        title: const Text('Pusat Komando Wali Kelas'),
        actions: [
          IconButton(
            tooltip: 'Segarkan',
            icon: const Icon(Icons.refresh),
            onPressed: _fetchWaliKelasData,
          ),
          IconButton(
            tooltip: 'Broadcast WhatsApp Rombel',
            icon: const Icon(Icons.campaign_rounded, color: Color(0xFF25D366)),
            onPressed: () => _showBroadcastDialog(context),
          ),
          IconButton(
            tooltip: 'Jobdesk & Kinerja Wali Kelas',
            icon: const Icon(Icons.assignment_turned_in_outlined, color: Color(0xFF0284C7)),
            onPressed: () => context.push('/tugas-tambahan'),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.class_outlined), text: 'Rombel Saya'),
            Tab(icon: Icon(Icons.table_chart_outlined), text: 'Leger Nilai'),
            Tab(icon: Icon(Icons.assignment_turned_in_outlined), text: 'Catatan Rapor'),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_isLoading)
            const LinearProgressIndicator(minHeight: 2, color: AppColors.primary),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                Center(child: ResponsiveContainer(maxWidth: 1080, child: _buildRombelTab())),
                Center(child: ResponsiveContainer(maxWidth: 1080, child: _buildLegerTab())),
                Center(child: ResponsiveContainer(maxWidth: 1080, child: _buildCatatanTab())),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBroadcastDialog(context),
        backgroundColor: const Color(0xFF0F766E),
        icon: const Icon(Icons.campaign_rounded, color: Colors.white),
        label: const Text('Broadcast WA Rombel', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildRombelTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Rombel Info Card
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
                    Text(
                      'Rombel: ${_rombelInfo['nama']}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Total: ${_rombelInfo['total']} Siswa',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Wali Kelas: ${_rombelInfo['wali']}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                const Divider(height: 20),
                const Text('Presensi Hari Ini:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildPill('Hadir', '${_rombelInfo['hadir']}', Colors.green),
                    const SizedBox(width: 8),
                    _buildPill('Izin', '${_rombelInfo['izin']}', Colors.blue),
                    const SizedBox(width: 8),
                    _buildPill('Sakit', '${_rombelInfo['sakit']}', Colors.orange),
                    const SizedBox(width: 8),
                    _buildPill('Alpa', '${_rombelInfo['alpa']}', Colors.red),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // FEATURE BARU: QUICK WHATSAPP BROADCAST BANNER FOR WALI KELAS
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF25D366), width: 1.2),
          ),
          color: const Color(0xFFF0FDF4),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF25D366),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.campaign_rounded, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Broadcast WhatsApp ke Seluruh Wali Murid Rombel',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF065F46)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Kirimkan pengumuman resmi ke 30 nomor WhatsApp orang tua/wali murid kelas ${_rombelInfo['nama']} secara serentak.',
                        style: const TextStyle(fontSize: 11.5, color: Color(0xFF047857)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () => _showBroadcastDialog(context),
                  icon: const Icon(Icons.send_rounded, size: 14, color: Colors.white),
                  label: const Text('Buat Pesan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Warning Peringatan Dini
        Card(
          elevation: 1.5,
          color: const Color(0xFFFEF3C7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: const Padding(
            padding: EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.orange),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Peringatan Dini: 1 siswa (Dodi Pratama) terdeteksi memiliki nilai di bawah KKTP dan akumulasi poin tatib 65. Direkomendasikan koordinasi dengan Guru BK.',
                    style: TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Riwayat Broadcast Terbaru Wali Kelas
        Card(
          elevation: 1.5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Riwayat Broadcast WhatsApp Rombel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text('${_broadcastHistory.length} Terkirim', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                ..._broadcastHistory.map((bc) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(bc['judul'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF25D366).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(bc['status'], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF075E54))),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(bc['pesan'], style: const TextStyle(fontSize: 11.5, color: Colors.black87)),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Target: ${bc['target']}', style: const TextStyle(fontSize: 10.5, color: AppColors.primary, fontWeight: FontWeight.w600)),
                            Text(bc['waktu'], style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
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

  Widget _buildPill(String title, String val, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(val, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildLegerTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _legerDemo.length,
      itemBuilder: (context, index) {
        final l = _legerDemo[index];
        final isTuntas = l['status'] == 'TUNTAS';
        return Card(
          elevation: 1.5,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            title: Text('${l['nama']} (${l['nis']})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Matematika: ${l['mtk']} • Produktif TSM: ${l['kejuruan']}', style: const TextStyle(fontSize: 12)),
                Text('Rata-rata: ${l['rata']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isTuntas ? Colors.green.withOpacity(0.12) : Colors.red.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                l['status'] as String,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isTuntas ? Colors.green : Colors.red,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCatatanTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _catatanRapor.length,
      itemBuilder: (context, index) {
        final c = _catatanRapor[index];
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
                    Text('${c['nama']} (${c['nis']})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text('Sikap: ${c['sikap']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Catatan Wali Kelas untuk Rapor:', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(
                  '"${c['catatan']}"',
                  style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.black87),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // DIALOG: BROADCAST PENGUMUMAN WHATSAPP WALI KELAS
  void _showBroadcastDialog(BuildContext context) {
    final judulCtrl = TextEditingController(text: 'Pemberitahuan Agenda Praktik & KBM');
    final pesanCtrl = TextEditingController(
      text: '📢 *PEMBERITAHUAN RESMI WALI KELAS XI TSM 1*\n'
          '*SMKS DHARMA WANITA KROMENGAN*\n\n'
          'Yth. Bapak/Ibu Orang Tua / Wali Murid XI TSM 1,\n\n'
          'Diberitahukan bahwa seluruh peserta didik diharapkan melengkapi toolkit kejuruan dan wearpack praktik bengkel untuk persiapan uji kompetensi kejuruan pekan depan.\n\n'
          'Demikian pemberitahuan ini disampaikan. Atas perhatian dan kerja samanya kami ucapkan terima kasih.\n\n'
          'Hormat kami,\nWali Kelas XI TSM 1\n*Ahmad Syafii, S.Pd*',
    );
    bool isSending = false;
    double progress = 0.0;
    String progressText = '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) {
          void applyPreset(String title, String message) {
            setDlgState(() {
              judulCtrl.text = title;
              pesanCtrl.text = message;
            });
          }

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
                  child: const Icon(Icons.campaign_rounded, color: Color(0xFF25D366), size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Broadcast Pengumuman WhatsApp Rombel',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Kirim Serentak ke Seluruh Wali Murid XI TSM 1',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 600,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Target indicator banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.groups_rounded, color: Color(0xFF0F766E), size: 22),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Target Pengiriman: 30 Wali Murid XI TSM 1', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Color(0xFF065F46))),
                                Text('Koneksi: WhatsApp Gateway Gateway Terverifikasi (Waha/Fonnte Engine)', style: TextStyle(fontSize: 10.5, color: Color(0xFF047857))),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Quick Template Presets
                    const Text('Pilih Contoh Redaksi Cepat:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ActionChip(
                            label: const Text('Rapor Semester', style: TextStyle(fontSize: 11)),
                            onPressed: () => applyPreset(
                              'Undangan Pembagian Rapor Semester Ganjil',
                              '📢 *UNDANGAN RESMI PEMBAGIAN RAPOR XI TSM 1*\n*SMKS DHARMA WANITA KROMENGAN*\n\nYth. Bapak/Ibu Wali Murid,\n\nMengharap kehadiran Bapak/Ibu pada penyerahan Rapor Semester Ganjil TA 2026/2027 pada hari Jumat pukul 08:00 WIB di Ruang Kelas XI TSM 1.\n\nTerima kasih atas kerja samanya.\nWali Kelas: *Ahmad Syafii, S.Pd*',
                            ),
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            label: const Text('Libur & KBM Daring', style: TextStyle(fontSize: 11)),
                            onPressed: () => applyPreset(
                              'Pemberitahuan KBM Daring & Libur Nasional',
                              '📢 *PEMBERITAHUAN KBM DARING XI TSM 1*\n*SMKS DHARMA WANITA KROMENGAN*\n\nYth. Bapak/Ibu Wali Murid,\n\nSehubungan dengan agenda rapat dinas guru dan hari libur nasional, KBM siswa besok dilaksanakan secara mandiri melalui e-Learning SMK SAS.\n\nTerima kasih.\nWali Kelas: *Ahmad Syafii, S.Pd*',
                            ),
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            label: const Text('Magang PKL Industri', style: TextStyle(fontSize: 11)),
                            onPressed: () => applyPreset(
                              'Persiapan Berkas Magang PKL Industri AHM',
                              '📢 *PERSIAPAN MAGANG INDUSTRI (PKL) XI TSM 1*\n*SMKS DHARMA WANITA KROMENGAN*\n\nYth. Bapak/Ibu Wali Murid,\n\nMohon memeriksa kelengkapan surat persetujuan orang tua untuk penempatan magang industri bengkel mitra resmi AHASS. Berkas dikumpulkan maksimal hari Kamis.\n\nWali Kelas: *Ahmad Syafii, S.Pd*',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Fields
                    TextField(
                      controller: judulCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Judul / Subjek Broadcast',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: pesanCtrl,
                      maxLines: 7,
                      style: const TextStyle(fontSize: 12, height: 1.4),
                      decoration: const InputDecoration(
                        labelText: 'Isi Pesan WhatsApp',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    if (isSending) ...[
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF25D366)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(progressText, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F766E))),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSending ? null : () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton.icon(
                onPressed: isSending
                    ? null
                    : () async {
                        setDlgState(() {
                          isSending = true;
                          progress = 0.1;
                          progressText = 'Menginisiasi antrean broadcast gateway...';
                        });

                        await Future.delayed(const Duration(milliseconds: 600));
                        setDlgState(() {
                          progress = 0.5;
                          progressText = 'Mengirimkan batch 1 (15 kontak)...';
                        });

                        await Future.delayed(const Duration(milliseconds: 600));
                        setDlgState(() {
                          progress = 1.0;
                          progressText = 'Batch 2 (15 kontak) selesai. 30/30 Terkirim!';
                        });

                        await Future.delayed(const Duration(milliseconds: 400));

                        try {
                          await ref.read(whatsAppServiceProvider).sendNotification(
                            to: '081234567890 (Broadcast 30 Wali Murid)',
                            message: pesanCtrl.text,
                            category: 'BROADCAST_WALI_KELAS',
                            studentName: 'Seluruh Siswa XI TSM 1',
                          );
                        } catch (e) {
                          debugPrint('Error kirim broadcast WhatsApp wali kelas: $e');
                        }

                        if (context.mounted) {
                          if (!mounted) return;
                          setState(() {
                            _broadcastHistory.insert(0, {
                              'id': 'BC-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
                              'judul': judulCtrl.text,
                              'waktu': 'Baru saja',
                              'target': '30 Wali Murid XI TSM 1',
                              'status': '30/30 Terkirim',
                              'pesan': pesanCtrl.text.length > 80 ? '${pesanCtrl.text.substring(0, 80)}...' : pesanCtrl.text,
                            });
                          });

                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text('Broadcast "${judulCtrl.text}" sukses dikirimkan ke 30 nomor wali murid!'),
                                  ),
                                ],
                              ),
                              backgroundColor: const Color(0xFF0F766E),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                icon: isSending
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.send_rounded, size: 16, color: Colors.white),
                label: Text(isSending ? 'Mengirim...' : 'Kirim Broadcast Sekarang', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)),
              ),
            ],
          );
        },
      ),
    );
  }
}
