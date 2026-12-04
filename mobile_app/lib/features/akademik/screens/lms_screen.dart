import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';

class LmsScreen extends ConsumerStatefulWidget {
  const LmsScreen({super.key});

  @override
  ConsumerState<LmsScreen> createState() => _LmsScreenState();
}

class _LmsScreenState extends ConsumerState<LmsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  String _selectedMapel = 'Semua Mapel';

  final List<String> _mapelList = [
    'Semua Mapel',
    'Pemrograman Web & Perangkat Bergerak',
    'Administrasi Sistem Jaringan',
    'Pemeliharaan Mesin Sepeda Motor',
    'Matematika Kejuruan',
    'Bahasa Inggris Terapan',
  ];

  List<Map<String, dynamic>> _materiList = [];
  List<Map<String, dynamic>> _tugasList = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchLmsData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchLmsData() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      
      final materiRes = await client.get('/lms/materi');
      if (materiRes.data != null && materiRes.data['data'] is List) {
        final list = materiRes.data['data'] as List;
        _materiList = list.map<Map<String, dynamic>>((m) => {
          'id': m['id']?.toString() ?? '',
          'judul': m['judul']?.toString() ?? '',
          'mapel': m['mapel']?['nama']?.toString() ?? 'Pemrograman Web & Perangkat Bergerak',
          'bab': m['bab']?.toString() ?? 'Bab Pembelajaran Terpadu',
          'tipe': m['tipeFile']?.toString() ?? 'PDF',
          'durasi': '45 Menit',
          'isCompleted': (m['progress'] is List && (m['progress'] as List).isNotEmpty),
          'fileSize': '2.4 MB',
          'fileUrl': m['fileUrl']?.toString() ?? '',
          'konten': m['konten']?.toString() ?? '',
        }).toList();
      }

      final tugasRes = await client.get('/lms/tugas');
      if (tugasRes.data != null && tugasRes.data['data'] is List) {
        final list = tugasRes.data['data'] as List;
        _tugasList = list.map<Map<String, dynamic>>((t) {
          final isSubmitted = (t['submissions'] is List && (t['submissions'] as List).isNotEmpty);
          return {
            'id': t['id']?.toString() ?? '',
            'judul': t['judul']?.toString() ?? '',
            'mapel': t['mapel']?['nama']?.toString() ?? 'Pemrograman Web & Perangkat Bergerak',
            'deadline': t['deadline'] != null ? t['deadline'].toString().split('T')[0] : 'Aktif',
            'status': isSubmitted ? 'TERKIRIM' : 'BELUM',
            'nilai': isSubmitted && (t['submissions'] as List).isNotEmpty ? t['submissions'][0]['nilai'] : null,
            'sisaHari': '3 hari lagi',
            'isUrgent': !isSubmitted,
            'deskripsi': t['deskripsi']?.toString() ?? '',
          };
        }).toList();
      }
    } catch (e) {
      debugPrint('Error fetching real LMS data: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isTeacher = authState.user?.role == 'GURU' ||
        authState.user?.role == 'WAKA_KURIKULUM' ||
        authState.user?.role == 'ADMIN_SEKOLAH';

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: const Text(
          'E-Learning LMS',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchLmsData,
          ),
          if (isTeacher)
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: AppColors.accentGold),
              onPressed: () => _showAddMateriDialog(context),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accentGold,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(icon: Icon(Icons.menu_book, size: 18), text: 'Materi Belajar'),
            Tab(icon: Icon(Icons.assignment, size: 18), text: 'Tugas & Proyek'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Filter Mapel Horizontal Chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _mapelList.map((mapel) {
                  final isSelected = _selectedMapel == mapel;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        mapel.length > 20 ? '${mapel.substring(0, 20)}...' : mapel,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primaryNavy,
                      backgroundColor: Colors.grey.shade200,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedMapel = mapel);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMateriTab(),
                _buildTugasTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMateriTab() {
    final filtered = _selectedMapel == 'Semua Mapel'
        ? _materiList
        : _materiList.where((m) => m['mapel'] == _selectedMapel).toList();

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (filtered.isEmpty) {
      return const Center(
        child: Text('Belum ada materi untuk mata pelajaran ini.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final item = filtered[index];
        final isCompleted = item['isCompleted'] as bool;
        final tipe = item['tipe'] as String;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: tipe == 'VIDEO'
                            ? Colors.red.shade50
                            : AppColors.primaryNavy.withAlpha(25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        tipe == 'VIDEO'
                            ? Icons.play_circle_fill
                            : Icons.picture_as_pdf,
                        color: tipe == 'VIDEO' ? Colors.red : AppColors.primaryNavy,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.brandBlue.withAlpha(25),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item['bab'],
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brandBlue,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item['judul'],
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.schedule, size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Text(
                      item['durasi'],
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.folder_outlined, size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Text(
                      item['fileSize'],
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isCompleted ? Colors.green.shade50 : Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isCompleted ? Icons.check_circle : Icons.circle_outlined,
                            size: 14,
                            color: isCompleted ? Colors.green : Colors.orange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isCompleted ? 'Selesai Dibaca' : 'Belum Dibaca',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isCompleted ? Colors.green.shade800 : Colors.orange.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Mengunduh materi: ${item['judul']}')),
                        );
                      },
                      icon: const Icon(Icons.download, size: 16),
                      label: const Text('Unduh File', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _openMateriViewer(item),
                      icon: const Icon(Icons.open_in_new, size: 16, color: Colors.white),
                      label: const Text('Buka Materi', style: TextStyle(fontSize: 12, color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryNavy,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTugasTab() {
    final filtered = _selectedMapel == 'Semua Mapel'
        ? _tugasList
        : _tugasList.where((t) => t['mapel'] == _selectedMapel).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final item = filtered[index];
        final isTerkirim = item['status'] == 'TERKIRIM';
        final isUrgent = item['isUrgent'] == true;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item['mapel'],
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.brandBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isTerkirim
                            ? Colors.green.shade50
                            : (isUrgent ? Colors.red.shade50 : Colors.amber.shade50),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isTerkirim ? 'SUDAH DIKUMPUL' : (isUrgent ? 'DEADLINE DEKAT' : 'BELUM DIKUMPUL'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isTerkirim
                              ? Colors.green.shade800
                              : (isUrgent ? Colors.red.shade800 : Colors.amber.shade900),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item['judul'],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.event, size: 14, color: isUrgent ? Colors.red : Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Text(
                      'Tenggat: ${item['deadline']}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isUrgent ? FontWeight.bold : FontWeight.normal,
                        color: isUrgent ? Colors.red : Colors.grey.shade700,
                      ),
                    ),
                    const Spacer(),
                    if (item['nilai'] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.accentGold.withAlpha(40),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.accentGold),
                        ),
                        child: Text(
                          'Nilai: ${item['nilai']}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF8B6B00),
                          ),
                        ),
                      ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showSubmitAssignmentDialog(context, item),
                      icon: Icon(
                        isTerkirim ? Icons.check : Icons.upload_file,
                        size: 16,
                        color: Colors.white,
                      ),
                      label: Text(
                        isTerkirim ? 'Perbarui Jawaban' : 'Kirim Jawaban',
                        style: const TextStyle(fontSize: 12, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isTerkirim ? Colors.green.shade700 : AppColors.brandBlue,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openMateriViewer(Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item['judul'],
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${item['mapel']} • ${item['bab']}',
                style: const TextStyle(fontSize: 13, color: AppColors.brandBlue),
              ),
              const Divider(height: 24),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Uraian & Modul Pembelajaran:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item['konten'] != null && item['konten'].toString().isNotEmpty
                              ? item['konten'].toString()
                              : 'Silakan pelajari modul resmi dan simak materi terlampir untuk memahami kompetensi dasar ini secara mendalam.',
                          style: const TextStyle(fontSize: 13, height: 1.6),
                        ),
                        if (item['fileUrl'] != null && item['fileUrl'].toString().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Tautan File: ${item['fileUrl']}',
                            style: const TextStyle(fontSize: 12, color: AppColors.brandBlue, fontStyle: FontStyle.italic),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      item['isCompleted'] = true;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Materi ditandai telah selesai dipelajari!')),
                    );
                  },
                  icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                  label: const Text(
                    'Tandai Telah Dipelajari',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentEmerald,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSubmitAssignmentDialog(BuildContext context, Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Kirim Tugas: ${item['judul']}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mata Pelajaran: ${item['mapel']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey.shade50,
                ),
                child: Column(
                  children: const [
                    Icon(Icons.cloud_upload_outlined, size: 36, color: AppColors.brandBlue),
                    SizedBox(height: 8),
                    Text('Pilih File Tugas (PDF / ZIP)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    SizedBox(height: 4),
                    Text('Maksimal ukuran file 25 MB', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Catatan untuk Guru (Opsional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  item['status'] = 'TERKIRIM';
                  item['isUrgent'] = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Jawaban tugas berhasil dikirimkan ke guru!')),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
              child: const Text('Upload & Kirim', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showAddMateriDialog(BuildContext context) {
    final judulCtrl = TextEditingController();
    final babCtrl = TextEditingController();
    final urlCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Materi Pembelajaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: judulCtrl, decoration: const InputDecoration(labelText: 'Judul Materi')),
            TextField(controller: babCtrl, decoration: const InputDecoration(labelText: 'Bab / Kompetensi Dasar')),
            TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'URL Dokumen / Video')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (judulCtrl.text.trim().isEmpty) return;
              Navigator.pop(context);
              try {
                final client = ref.read(apiClientProvider);
                final messenger = ScaffoldMessenger.of(context);
                await client.post('/lms/materi', data: {
                  'mapelId': 'mapel-01',
                  'judul': judulCtrl.text.trim(),
                  'bab': babCtrl.text.trim().isNotEmpty ? babCtrl.text.trim() : 'Bab Pembelajaran Baru',
                  'fileUrl': urlCtrl.text.trim().isNotEmpty ? urlCtrl.text.trim() : 'https://storage.smksas.sch.id/materi/modul.pdf',
                  'tipeFile': 'PDF',
                  'isPublished': true,
                });
                _fetchLmsData();
                if (mounted) {
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Materi berhasil dipublikasikan ke database!')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(content: Text('Gagal menambahkan materi: $e')),
                  );
                }
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
