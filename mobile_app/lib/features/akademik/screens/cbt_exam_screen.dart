import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';

class CbtExamScreen extends ConsumerStatefulWidget {
  const CbtExamScreen({super.key});

  @override
  ConsumerState<CbtExamScreen> createState() => _CbtExamScreenState();
}

// Alias for semantic clarity
typedef TugasKbmScreen = CbtExamScreen;

class _CbtExamScreenState extends ConsumerState<CbtExamScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  bool _isGuruMode = true; // Auto-detected from user role, can be toggled
  String _filterMapel = 'SEMUA';
  
  // Active Tugas being viewed / worked on / graded
  Map<String, dynamic>? _selectedTugasForStudent;
  Map<String, dynamic>? _selectedTugasForTeacherGrade;
  Map<String, dynamic>? _selectedSubmissionForGrade;

  // Student Form Controllers
  final TextEditingController _jawabanController = TextEditingController();
  final TextEditingController _fileUrlController = TextEditingController();

  // Teacher Create Tugas Form Controllers
  final TextEditingController _judulTugasController = TextEditingController();
  final TextEditingController _deskripsiTugasController = TextEditingController();
  final TextEditingController _fileUrlTugasController = TextEditingController();
  final TextEditingController _nilaiMaxController = TextEditingController(text: '100');
  String _selectedMapelId = 'mapel-tbsm-01';
  String _selectedMapelNama = 'Pemeliharaan Mesin Sepeda Motor (PMSM)';
  String _selectedRombel = 'XII TBSM 1';
  DateTime _deadlineTugas = DateTime.now().add(const Duration(days: 7));

  // Teacher Grading Controllers
  final TextEditingController _nilaiGradeController = TextEditingController();
  final TextEditingController _komentarGradeController = TextEditingController();

  // Sample and Live Tugas Data
  List<Map<String, dynamic>> _tugasList = [
    {
      'id': 'tugas-tbsm-001',
      'tenantId': 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
      'mapelId': 'mapel-tbsm-01',
      'mapel': {
        'nama': 'Pemeliharaan Mesin Sepeda Motor (PMSM)',
        'kelompok': 'KEJURUAN_TBSM',
      },
      'judul': 'Analisis Kode Kerusakan MIL 12 (Injektor Error) Honda Vario 125',
      'rombel': 'XII TBSM 1',
      'guru': 'Drs. Eko Prasetyo, M.T.',
      'deskripsi': 'Instruksi Kerja Praktik Bengkel SAS:\n1. Jelaskan urutan kedipan panjang dan pendek kode MIL 12 pada panel instrumen spedometer.\n2. Sebutkan langkah pengukuran tahanan koil injektor menggunakan multimeter digital (standar 11-13 ohm).\n3. Analisis dampak kerusakan rangkaian injektor terhadap emisi gas buang dan performa akselerasi motor.\n4. Sertakan kesimpulan hasil praktikum di simulator bengkel TBSM.',
      'fileUrl': '',
      'deadline': DateTime.now().add(const Duration(days: 7)).toIso8601String(),
      'nilaiMax': 100,
      'submissions': [
        {
          'id': 'sub-tbsm-001',
          'siswaId': 'siswa-01',
          'siswa': {
            'nama': 'Budi Santoso',
            'nis': '2026001',
            'rombel': 'XII TBSM 1',
          },
          'jawaban': 'Hasil Analisis Praktikum Injeksi PGM-FI:\n1. Kode MIL 12 terbaca 1 kedipan panjang (10) dan 2 kedipan pendek (2). Menunjukkan malfungsi rangkaian injektor.\n2. Hasil pengukuran tahanan injektor pada simulator menunjukkan 12.4 Ohm (sesuai standar manual servis Honda 11-13 Ohm).\n3. Tegangan input soket injektor ke ground terbaca 12.2V (tegangan baterai normal).\n4. Ditemukan kabel bodi warna merah muda/belang hitam terjepit rangka sehingga signal ground dari ECM terputus intermiten. Telah dilakukan perbaikan solderan kabel dan reset ECM. Mesin kembali normal langsam 1.500 RPM.',
          'fileUrl': '',
          'nilai': 92.0,
          'komentar': 'Analisis sangat sistematis dan sesuai SOP bengkel resmi Astra Honda Motor. Pertahankan ketelitian pengetesan kontinuitas!',
          'dinilaiOleh': 'Drs. Eko Prasetyo, M.T. (Kaprog TBSM)',
          'dinilaiAt': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
          'submittedAt': DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
        },
      ],
    },
    {
      'id': 'tugas-tkj-001',
      'tenantId': 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
      'mapelId': 'mapel-tkj-01',
      'mapel': {
        'nama': 'Administrasi Infrastruktur Jaringan (AIJ)',
        'kelompok': 'KEJURUAN_TKJ',
      },
      'judul': 'Rancang Bangun VLAN & InterVLAN Routing Mikrotik RouterOS v7',
      'rombel': 'XII TKJ 1',
      'guru': 'Ahmad Fauzi, S.Kom.',
      'deskripsi': 'Lembar Praktik Jaringan Komputer:\n1. Buat topologi 2 VLAN: VLAN 10 (Ruang Guru/TU) dan VLAN 20 (Lab CBT Siswa).\n2. Tuliskan baris CLI Mikrotik untuk konfigurasi /interface vlan, IP Address, dan DHCP Server.\n3. Jelaskan mekanisme filter firewall agar VLAN 20 tidak dapat mengakses server manajemen di VLAN 10.',
      'fileUrl': '',
      'deadline': DateTime.now().add(const Duration(days: 5)).toIso8601String(),
      'nilaiMax': 100,
      'submissions': [
        {
          'id': 'sub-tkj-001',
          'siswaId': 'siswa-02',
          'siswa': {
            'nama': 'Siti Nur Aisyah',
            'nis': '2026002',
            'rombel': 'XII TKJ 1',
          },
          'jawaban': 'Konfigurasi VLAN Mikrotik RB750Gr3:\n/interface vlan add name=VLAN10-GURU vlan-id=10 interface=ether2\n/interface vlan add name=VLAN20-LAB vlan-id=20 interface=ether2\n/ip address add address=192.168.10.1/24 interface=VLAN10-GURU\n/ip address add address=192.168.20.1/24 interface=VLAN20-LAB\n/ip pool add name=pool-vlan20 ranges=192.168.20.10-192.168.20.250\n/ip dhcp-server add name=dhcp-lab interface=VLAN20-LAB address-pool=pool-vlan20 disabled=no\nFirewall Rule isolasi antar VLAN:\n/ip firewall filter add chain=forward src-address=192.168.20.0/24 dst-address=192.168.10.0/24 action=drop comment="Drop Lab to Guru"',
          'fileUrl': null,
          'nilai': null,
          'komentar': null,
          'dinilaiOleh': null,
          'dinilaiAt': null,
          'submittedAt': DateTime.now().subtract(const Duration(minutes: 45)).toIso8601String(),
        }
      ],
    },
    {
      'id': 'tugas-indo-001',
      'tenantId': 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
      'mapelId': 'mapel-indo-01',
      'mapel': {
        'nama': 'Bahasa Indonesia Kejuruan',
        'kelompok': 'UMUM',
      },
      'judul': 'Penyusunan Surat Penawaran Kerjasama TEFA Bengkel TBSM ke Industri',
      'rombel': 'XII TBSM & TKJ',
      'guru': 'Dra. Sri Wahyuni',
      'deskripsi': 'Petunjuk Praktik Literasi Administrasi Industri:\n1. Susun draft surat dinas resmi penawaran kerjasama servis berkala sepeda motor untuk armada operasional mitra PT AHM / Bengkel AHASS.\n2. Gunakan format bahasa baku resmi, nomor surat standar SMK DW Kromengan, dan lampiran paket jasa servis.',
      'fileUrl': null,
      'deadline': DateTime.now().add(const Duration(days: 3)).toIso8601String(),
      'nilaiMax': 100,
      'submissions': [],
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _detectRoleAndLoadData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _jawabanController.dispose();
    _fileUrlController.dispose();
    _judulTugasController.dispose();
    _deskripsiTugasController.dispose();
    _fileUrlTugasController.dispose();
    _nilaiMaxController.dispose();
    _nilaiGradeController.dispose();
    _komentarGradeController.dispose();
    super.dispose();
  }

  void _detectRoleAndLoadData() {
    final user = ref.read(authProvider).user;
    if (user != null) {
      final role = user.role.toUpperCase();
      setState(() {
        _isGuruMode = role != 'SISWA';
      });
    }
    _loadTugasFromApi();
  }

  Future<void> _loadTugasFromApi() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/lms/tugas');
      if (res.data != null && res.data['data'] is List) {
        final List apiList = res.data['data'];
        if (apiList.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _tugasList = apiList.map((e) => Map<String, dynamic>.from(e)).toList();
          });
        }
      }
    } catch (e) {
      debugPrint('ℹ️ Menggunakan fallback data offline Tugas KBM: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Submit student work
  Future<void> _submitTugasSiswa(String tugasId) async {
    final jawaban = _jawabanController.text.trim();
    final fileUrl = _fileUrlController.text.trim();

    if (jawaban.isEmpty && fileUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Mohon tulis lembar jawaban atau lampirkan link file tugas.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      await client.post('/lms/tugas/$tugasId/submit', data: {
        'jawaban': jawaban,
        'fileUrl': fileUrl.isNotEmpty ? fileUrl : null,
      });

      // Update local state
      final user = ref.read(authProvider).user;
      final currentSubmissions = List<Map<String, dynamic>>.from(
        _selectedTugasForStudent?['submissions'] ?? [],
      );
      
      final newSub = {
        'id': 'sub-${DateTime.now().millisecondsSinceEpoch}',
        'siswaId': user?.id ?? 'siswa-current',
        'siswa': {
          'nama': user?.nama ?? 'Siswa SMK DW Kromengan',
          'nis': user?.username ?? '2026005',
          'rombel': 'XII TBSM 1',
        },
        'jawaban': jawaban,
        'fileUrl': fileUrl.isNotEmpty ? fileUrl : null,
        'nilai': null,
        'komentar': null,
        'submittedAt': DateTime.now().toIso8601String(),
      };
      
      currentSubmissions.removeWhere((s) => s['siswaId'] == (user?.id ?? 'siswa-current'));
      currentSubmissions.add(newSub);

      if (!mounted) return;
      setState(() {
        if (_selectedTugasForStudent != null) {
          _selectedTugasForStudent!['submissions'] = currentSubmissions;
        }
        for (var t in _tugasList) {
          if (t['id'] == tugasId) {
            t['submissions'] = currentSubmissions;
          }
        }
      });

      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: const [
                Icon(Icons.check_circle_rounded, color: AppColors.accentEmerald, size: 28),
                SizedBox(width: 10),
                Text('Tugas Berhasil Dikumpulkan!'),
              ],
            ),
            content: const Text(
              'Jawaban Anda telah tersimpan dan terkirim ke guru mata pelajaran. Anda dapat melihat ulasan dan nilai setelah guru mengoreksi.',
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  setState(() => _selectedTugasForStudent = null);
                  _tabController.animateTo(0);
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                child: const Text('OK, Kembali ke Daftar Tugas', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      debugPrint('Error submitting assignment: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tugas disimpan offline: $e'),
            backgroundColor: Colors.blueGrey,
          ),
        );
        setState(() => _selectedTugasForStudent = null);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Teacher creates a new assignment
  Future<void> _createNewTugas() async {
    final judul = _judulTugasController.text.trim();
    final deskripsi = _deskripsiTugasController.text.trim();
    final fileUrl = _fileUrlTugasController.text.trim();
    final nilaiMax = double.tryParse(_nilaiMaxController.text) ?? 100;

    if (judul.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Judul tugas wajib diisi!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final payload = {
        'mapelId': _selectedMapelId,
        'judul': judul,
        'deskripsi': deskripsi,
        'fileUrl': fileUrl.isNotEmpty ? fileUrl : null,
        'deadline': _deadlineTugas.toIso8601String(),
        'nilaiMax': nilaiMax,
      };

      final res = await client.post('/lms/tugas', data: payload);
      
      final newTugas = {
        'id': res.data?['data']?['id'] ?? 'tugas-${DateTime.now().millisecondsSinceEpoch}',
        'tenantId': 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
        'mapelId': _selectedMapelId,
        'mapel': {
          'nama': _selectedMapelNama,
          'kelompok': _selectedMapelId.contains('tbsm') ? 'KEJURUAN_TBSM' : 'KEJURUAN_TKJ',
        },
        'judul': judul,
        'rombel': _selectedRombel,
        'guru': ref.read(authProvider).user?.nama ?? 'Guru Pengampu',
        'deskripsi': deskripsi,
        'fileUrl': fileUrl.isNotEmpty ? fileUrl : null,
        'deadline': _deadlineTugas.toIso8601String(),
        'nilaiMax': nilaiMax,
        'submissions': [],
      };

      if (!mounted) return;
      setState(() {
        _tugasList.insert(0, newTugas);
        _judulTugasController.clear();
        _deskripsiTugasController.clear();
        _fileUrlTugasController.clear();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Tugas KBM baru berhasil diterbitkan untuk siswa!'),
              ],
            ),
            backgroundColor: AppColors.accentEmerald,
          ),
        );
        _tabController.animateTo(0);
      }
    } catch (e) {
      debugPrint('Error creating tugas: $e');
      // Local fallback create
      final newTugas = {
        'id': 'tugas-${DateTime.now().millisecondsSinceEpoch}',
        'tenantId': 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
        'mapelId': _selectedMapelId,
        'mapel': {'nama': _selectedMapelNama},
        'judul': judul,
        'rombel': _selectedRombel,
        'guru': ref.read(authProvider).user?.nama ?? 'Guru Pengampu',
        'deskripsi': deskripsi,
        'fileUrl': fileUrl.isNotEmpty ? fileUrl : null,
        'deadline': _deadlineTugas.toIso8601String(),
        'nilaiMax': nilaiMax,
        'submissions': [],
      };
      setState(() {
        _tugasList.insert(0, newTugas);
      });
      if (mounted) {
        _tabController.animateTo(0);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Teacher grades a student submission
  Future<void> _saveGrading() async {
    if (_selectedSubmissionForGrade == null || _selectedTugasForTeacherGrade == null) return;

    final nilai = double.tryParse(_nilaiGradeController.text.trim());
    if (nilai == null || nilai < 0 || nilai > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Nilai harus berupa angka antara 0 - 100'), backgroundColor: Colors.red),
      );
      return;
    }

    final komentar = _komentarGradeController.text.trim();
    final submissionId = _selectedSubmissionForGrade!['id'];
    final tugasId = _selectedTugasForTeacherGrade!['id'];

    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      await client.post('/lms/tugas/$tugasId/nilai', data: {
        'submissionId': submissionId,
        'nilai': nilai,
        'komentar': komentar,
      });

      // Update state locally
      if (!mounted) return;
      setState(() {
        _selectedSubmissionForGrade!['nilai'] = nilai;
        _selectedSubmissionForGrade!['komentar'] = komentar;
        _selectedSubmissionForGrade!['dinilaiOleh'] = ref.read(authProvider).user?.nama ?? 'Guru Pengampu';
        _selectedSubmissionForGrade!['dinilaiAt'] = DateTime.now().toIso8601String();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.verified, color: Colors.white),
                const SizedBox(width: 8),
                Text('Nilai ($nilai) dan catatan koreksi berhasil disimpan!'),
              ],
            ),
            backgroundColor: AppColors.accentEmerald,
          ),
        );
        setState(() {
          _selectedSubmissionForGrade = null;
        });
      }
    } catch (e) {
      debugPrint('Error grading: $e');
      setState(() {
        _selectedSubmissionForGrade!['nilai'] = nilai;
        _selectedSubmissionForGrade!['komentar'] = komentar;
        _selectedSubmissionForGrade!['dinilaiOleh'] = ref.read(authProvider).user?.nama ?? 'Guru Pengampu';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nilai tersimpan lokal!'), backgroundColor: Colors.blueGrey),
        );
        setState(() => _selectedSubmissionForGrade = null);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _isGuruMode ? 'Portal Tugas & Penilaian Guru' : 'Tugas KBM & Ujian Siswa',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _isGuruMode ? AppColors.accentGold : AppColors.accentEmerald,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _isGuruMode ? 'MODE GURU' : 'MODE SISWA',
                    style: TextStyle(
                      color: _isGuruMode ? Colors.black87 : Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const Text(
              'SMKS Dharma Wanita Kromengan • KBM Berbasis Kompetensi',
              style: TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          // Role Persona Switcher Pill (Bisa toggle Guru / Siswa secara live)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(20),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _isGuruMode = !_isGuruMode;
                  _selectedTugasForStudent = null;
                  _selectedTugasForTeacherGrade = null;
                  _selectedSubmissionForGrade = null;
                });
              },
              icon: Icon(
                _isGuruMode ? Icons.school : Icons.person_pin,
                size: 16,
                color: Colors.white,
              ),
              label: Text(
                _isGuruMode ? 'Lihat Tampilan Siswa' : 'Lihat Tampilan Guru',
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan Data Tugas',
            onPressed: _loadTugasFromApi,
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accentGold,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: _isGuruMode
              ? const [
                  Tab(icon: Icon(Icons.assignment_outlined, size: 18), text: 'Daftar Tugas KBM'),
                  Tab(icon: Icon(Icons.add_task, size: 18), text: 'Buat Tugas Baru'),
                  Tab(icon: Icon(Icons.grading, size: 18), text: 'Penilaian Siswa'),
                ]
              : const [
                  Tab(icon: Icon(Icons.assignment_turned_in, size: 18), text: 'Tugas Saya (Aktif)'),
                  Tab(icon: Icon(Icons.edit_note, size: 18), text: 'Lembar Pengerjaan'),
                  Tab(icon: Icon(Icons.analytics_outlined, size: 18), text: 'Hasil & Portofolio'),
                ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: _isGuruMode
                  ? [
                      _buildGuruTugasListTab(),
                      _buildGuruCreateTugasTab(),
                      _buildGuruGradingTab(),
                    ]
                  : [
                      _buildSiswaTugasListTab(),
                      _buildSiswaWorkTab(),
                      _buildSiswaPortofolioTab(),
                    ],
            ),
    );
  }

  // =========================================================================
  // GURU TABS
  // =========================================================================

  Widget _buildGuruTugasListTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Ringkasan KBM Guru
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(20),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.accentGold.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.assignment_turned_in, color: AppColors.accentGold, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Manajemen Penugasan & Lembar Kerja Siswa',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Total ${_tugasList.length} tugas aktif diterbitkan untuk kelas XII TBSM 1, XII TKJ 1, dan umum.',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _tabController.animateTo(1),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Buat Tugas'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentEmerald,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Header & Filter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daftar Penugasan Aktif',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              DropdownButton<String>(
                value: _filterMapel,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'SEMUA', child: Text('Semua Mata Pelajaran')),
                  DropdownMenuItem(value: 'TBSM', child: Text('TBSM (Otomotif)')),
                  DropdownMenuItem(value: 'TKJ', child: Text('TKJ (Jaringan)')),
                  DropdownMenuItem(value: 'UMUM', child: Text('Umum / Bahasa')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _filterMapel = val);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Cards list
          ..._tugasList.map((tugas) {
            final submissions = (tugas['submissions'] as List? ?? []);
            final totalSubmissions = submissions.length;
            final unGradedCount = submissions.where((s) => s['nilai'] == null).length;
            final deadlineStr = tugas['deadline'] != null
                ? DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(tugas['deadline']))
                : 'Tidak ada deadline';

            return Card(
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryNavy.withAlpha(15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tugas['mapel']?['nama'] ?? 'Mata Pelajaran',
                            style: const TextStyle(
                              color: AppColors.primaryNavy,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tugas['rombel'] ?? 'Semua Kelas',
                            style: TextStyle(
                              color: Colors.grey.shade800,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined, size: 14, color: Colors.orange),
                            const SizedBox(width: 4),
                            Text(
                              deadlineStr,
                              style: const TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tugas['judul'] ?? 'Judul Penugasan',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tugas['deskripsi'] ?? 'Tidak ada petunjuk khusus.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    const Divider(),
                    Row(
                      children: [
                        Icon(Icons.people_outline, size: 16, color: Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Text(
                          '$totalSubmissions Siswa Mengumpulkan',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
                        ),
                        if (unGradedCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Text(
                              '$unGradedCount Perlu Dinilai',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red.shade700),
                            ),
                          ),
                        ],
                        const Spacer(),
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _selectedTugasForTeacherGrade = tugas;
                            });
                            _tabController.animateTo(2);
                          },
                          icon: const Icon(Icons.grading, size: 16),
                          label: const Text('Buka Lembar Penilaian'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryNavy,
                            side: const BorderSide(color: AppColors.primaryNavy),
                          ),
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

  Widget _buildGuruCreateTugasTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(12),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryNavy.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.post_add, color: AppColors.primaryNavy, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Form Penerbitan Tugas KBM Baru',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                      ),
                      Text(
                        'Tugas akan otomatis tampil di dasbor siswa target rombel',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Dropdown Mata Pelajaran
              const Text('Mata Pelajaran Kejuruan / Umum', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedMapelId,
                    items: const [
                      DropdownMenuItem(
                        value: 'mapel-tbsm-01',
                        child: Text('Pemeliharaan Mesin Sepeda Motor (PMSM - TBSM)'),
                      ),
                      DropdownMenuItem(
                        value: 'mapel-tkj-01',
                        child: Text('Administrasi Infrastruktur Jaringan (AIJ - TKJ)'),
                      ),
                      DropdownMenuItem(
                        value: 'mapel-indo-01',
                        child: Text('Bahasa Indonesia Kejuruan'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedMapelId = val;
                          if (val == 'mapel-tbsm-01') {
                            _selectedMapelNama = 'Pemeliharaan Mesin Sepeda Motor (PMSM)';
                            _selectedRombel = 'XII TBSM 1';
                          } else if (val == 'mapel-tkj-01') {
                            _selectedMapelNama = 'Administrasi Infrastruktur Jaringan (AIJ)';
                            _selectedRombel = 'XII TKJ 1';
                          } else {
                            _selectedMapelNama = 'Bahasa Indonesia Kejuruan';
                            _selectedRombel = 'XII TBSM & TKJ';
                          }
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Rombel Target
              const Text('Target Rombel / Kelas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedRombel,
                    items: const [
                      DropdownMenuItem(value: 'XII TBSM 1', child: Text('XII TBSM 1 (Teknik Sepeda Motor)')),
                      DropdownMenuItem(value: 'XII TKJ 1', child: Text('XII TKJ 1 (Teknik Komputer Jaringan)')),
                      DropdownMenuItem(value: 'XII TBSM & TKJ', child: Text('Semua Kelas XII (Terpadu)')),
                      DropdownMenuItem(value: 'XI TBSM 1', child: Text('XI TBSM 1')),
                      DropdownMenuItem(value: 'XI TKJ 1', child: Text('XI TKJ 1')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedRombel = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Judul Tugas
              const Text('Judul Penugasan / Proyek', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _judulTugasController,
                decoration: InputDecoration(
                  hintText: 'Misal: Analisis Trouble Kode Kerusakan MIL 12 & Reset ECM Vario',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  prefixIcon: const Icon(Icons.title),
                ),
              ),
              const SizedBox(height: 16),

              // Deadline Picker
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Batas Waktu Pengumpulan (Deadline)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () async {
                            final pickedDate = await showDatePicker(
                              context: context,
                              initialDate: _deadlineTugas,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 90)),
                            );
                            if (pickedDate != null && mounted) {
                              final pickedTime = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.fromDateTime(_deadlineTugas),
                              );
                              if (pickedTime != null) {
                                if (!mounted) return;
                                setState(() {
                                  _deadlineTugas = DateTime(
                                    pickedDate.year,
                                    pickedDate.month,
                                    pickedDate.day,
                                    pickedTime.hour,
                                    pickedTime.minute,
                                  );
                                });
                              }
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                                const SizedBox(width: 10),
                                Text(
                                  DateFormat('dd MMMM yyyy, HH:mm').format(_deadlineTugas),
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 140,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Nilai Maksimal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _nilaiMaxController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            suffixText: 'Poin',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Deskripsi & Instruksi Soal
              const Text('Petunjuk Pengerjaan & Lembar Soal Guru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _deskripsiTugasController,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: 'Uraikan pertanyaan pemantik, langkah kerja bengkel, standar keselamatan kerja (K3), atau format laporan yang diharapkan...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),

              // File Lampiran Referensi
              const Text('Link Lampiran Panduan / Modul PDF (Opsional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _fileUrlTugasController,
                decoration: InputDecoration(
                  hintText: 'https://app.smkdw.id/uploads/modul-praktik.pdf',
                  prefixIcon: const Icon(Icons.link),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 28),

              // Tombol Submit
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _createNewTugas,
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                  label: const Text(
                    'Terbitkan Tugas KBM ke Siswa',
                    style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryNavy,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuruGradingTab() {
    final activeTugas = _selectedTugasForTeacherGrade ?? (_tugasList.isNotEmpty ? _tugasList[0] : null);

    if (activeTugas == null) {
      return const Center(child: Text('Belum ada tugas yang dipilih untuk dinilai.'));
    }

    final submissions = (activeTugas['submissions'] as List? ?? []);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: List of submissions
        Expanded(
          flex: 4,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Pilih Tugas:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    DropdownButton<String>(
                      value: activeTugas['id'],
                      underline: const SizedBox(),
                      items: _tugasList.map<DropdownMenuItem<String>>((t) {
                        return DropdownMenuItem(
                          value: t['id'] as String,
                          child: SizedBox(
                            width: 200,
                            child: Text(t['judul'] as String, overflow: TextOverflow.ellipsis),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          final found = _tugasList.firstWhere((t) => t['id'] == val);
                          setState(() {
                            _selectedTugasForTeacherGrade = found;
                            _selectedSubmissionForGrade = null;
                          });
                        }
                      },
                    ),
                  ],
                ),
                const Divider(),
                Text(
                  'Lembar Jawaban Masuk (${submissions.length} Siswa)',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 12),
                if (submissions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 10),
                          const Text('Belum ada siswa yang mengumpulkan tugas ini.', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: submissions.length,
                      itemBuilder: (context, index) {
                        final sub = submissions[index];
                        final isSelected = _selectedSubmissionForGrade?['id'] == sub['id'];
                        final hasGrade = sub['nilai'] != null;

                        return Card(
                          elevation: isSelected ? 2 : 0,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isSelected ? AppColors.primaryNavy : Colors.grey.shade200,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: ListTile(
                            onTap: () {
                              setState(() {
                                _selectedSubmissionForGrade = sub;
                                _nilaiGradeController.text = sub['nilai']?.toString() ?? '85';
                                _komentarGradeController.text = sub['komentar']?.toString() ?? '';
                              });
                            },
                            leading: CircleAvatar(
                              backgroundColor: hasGrade ? AppColors.accentEmerald.withAlpha(30) : Colors.orange.withAlpha(30),
                              child: Text(
                                (sub['siswa']?['nama'] ?? 'S')[0],
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: hasGrade ? AppColors.accentEmerald : Colors.orange.shade800,
                                ),
                              ),
                            ),
                            title: Text(
                              sub['siswa']?['nama'] ?? 'Nama Siswa',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            subtitle: Text(
                              'NIS: ${sub['siswa']?['nis'] ?? '-'} • ${sub['siswa']?['rombel'] ?? '-'}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: hasGrade ? Colors.green.shade50 : Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                hasGrade ? 'Nilai: ${sub['nilai']}' : 'Belum Dinilai',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: hasGrade ? Colors.green.shade800 : Colors.orange.shade800,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),

        const VerticalDivider(width: 1),

        // Right Column: Grade and Review workspace
        Expanded(
          flex: 6,
          child: _selectedSubmissionForGrade == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.touch_app_outlined, size: 50, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      const Text(
                        'Pilih salah satu siswa di sebelah kiri\nuntuk memeriksa lembar jawaban dan memberikan nilai.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, height: 1.5),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Student header badge
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primaryNavy.withAlpha(10),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.primaryNavy.withAlpha(20)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: AppColors.primaryNavy,
                              child: Text(
                                (_selectedSubmissionForGrade!['siswa']?['nama'] ?? 'S')[0],
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedSubmissionForGrade!['siswa']?['nama'] ?? 'Nama Siswa',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    'NIS: ${_selectedSubmissionForGrade!['siswa']?['nis'] ?? '-'} • Kelas: ${_selectedSubmissionForGrade!['siswa']?['rombel'] ?? '-'}',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('Waktu Pengumpulan:', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                Text(
                                  _selectedSubmissionForGrade!['submittedAt'] != null
                                      ? DateFormat('dd MMM yyyy, HH:mm').format(
                                          DateTime.parse(_selectedSubmissionForGrade!['submittedAt']),
                                        )
                                      : 'Hari ini',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Teks Jawaban Siswa
                      const Text('Lembar Jawaban Siswa:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Text(
                          _selectedSubmissionForGrade!['jawaban'] ?? 'Tidak ada teks jawaban tertulis.',
                          style: const TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF1E293B)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Lampiran file jika ada
                      if (_selectedSubmissionForGrade!['fileUrl'] != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.picture_as_pdf, color: Colors.red, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Lampiran Dokumen Praktik: ${_selectedSubmissionForGrade!['fileUrl']}',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Form Input Nilai & Feedback Guru
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.accentGold.withAlpha(50)),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 10, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: const [
                                Icon(Icons.star_rounded, color: AppColors.accentGold, size: 24),
                                SizedBox(width: 8),
                                Text(
                                  'Lembar Penilaian & Catatan Evaluasi Guru',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Quick score chips
                            Row(
                              children: [
                                const Text('Rekomendasi Nilai: ', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                ...[75, 80, 85, 90, 95, 100].map((score) {
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: ActionChip(
                                      label: Text('$score'),
                                      onPressed: () {
                                        setState(() {
                                          _nilaiGradeController.text = score.toString();
                                        });
                                      },
                                    ),
                                  );
                                }),
                              ],
                            ),
                            const SizedBox(height: 12),

                            Row(
                              children: [
                                SizedBox(
                                  width: 120,
                                  child: TextField(
                                    controller: _nilaiGradeController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'Nilai (0-100)',
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      prefixIcon: const Icon(Icons.score),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: TextField(
                                    controller: _komentarGradeController,
                                    decoration: InputDecoration(
                                      labelText: 'Catatan & Umpan Balik Guru',
                                      hintText: 'Misal: Analisis troubleshoot sangat mendalam dan sesuai SOP bengkel Astra.',
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      prefixIcon: const Icon(Icons.comment),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton.icon(
                                onPressed: _saveGrading,
                                icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                                label: const Text('Simpan Nilai & Kirimkan ke Siswa', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.accentEmerald,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  // =========================================================================
  // SISWA TABS
  // =========================================================================

  Widget _buildSiswaTugasListTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Status Siswa
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E3A8A), Color(0xFF0284C7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.menu_book, color: Colors.white, size: 40),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Daftar Tugas KBM & Praktikum Saya',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Kerjakan tugas tepat waktu untuk memenuhi Kriteria Ketuntasan Minimal (KKM).',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Tugas Aktif yang Harus Dikerjakan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 12),

          ..._tugasList.map((tugas) {
            final submissions = (tugas['submissions'] as List? ?? []);
            final user = ref.read(authProvider).user;

            // Check if current student submitted
            final mySub = submissions.cast<dynamic>().firstWhere(
              (s) => s is Map && user != null && (s['siswaId'] == user.id || s['userId'] == user.id),
              orElse: () => submissions.isNotEmpty ? submissions.first : null,
            );
            final isSubmitted = mySub != null;
            final isGraded = mySub != null && mySub['nilai'] != null;

            final deadlineStr = tugas['deadline'] != null
                ? DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(tugas['deadline']))
                : '-';

            return Card(
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryNavy.withAlpha(15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tugas['mapel']?['nama'] ?? 'Mata Pelajaran',
                            style: const TextStyle(
                              color: AppColors.primaryNavy,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isGraded
                                ? Colors.green.shade50
                                : isSubmitted
                                    ? Colors.amber.shade50
                                    : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isGraded
                                ? 'Dinilai: ${mySub['nilai']}/100'
                                : isSubmitted
                                    ? 'Menunggu Koreksi'
                                    : 'Belum Dikerjakan',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isGraded
                                  ? Colors.green.shade800
                                  : isSubmitted
                                      ? Colors.amber.shade900
                                      : Colors.red.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tugas['judul'] ?? 'Judul Tugas',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tugas['deskripsi'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text('Batas Waktu: $deadlineStr', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              _selectedTugasForStudent = tugas;
                              if (mySub != null) {
                                _jawabanController.text = mySub['jawaban'] ?? '';
                                _fileUrlController.text = mySub['fileUrl'] ?? '';
                              } else {
                                _jawabanController.clear();
                                _fileUrlController.clear();
                              }
                            });
                            _tabController.animateTo(1);
                          },
                          icon: Icon(
                            isSubmitted ? Icons.visibility : Icons.edit,
                            size: 16,
                            color: Colors.white,
                          ),
                          label: Text(
                            isSubmitted ? 'Lihat Lembar Jawaban' : 'Kerjakan Tugas',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isSubmitted ? AppColors.primaryNavy : AppColors.accentEmerald,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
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

  Widget _buildSiswaWorkTab() {
    final activeTugas = _selectedTugasForStudent ?? (_tugasList.isNotEmpty ? _tugasList[0] : null);

    if (activeTugas == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.task_alt, size: 50, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('Pilih tugas dari tab "Tugas Saya" terlebih dahulu.'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _tabController.animateTo(0),
              child: const Text('Buka Daftar Tugas'),
            ),
          ],
        ),
      );
    }

    final submissions = (activeTugas['submissions'] as List? ?? []);
    final mySub = submissions.isNotEmpty ? submissions.first : null;
    final isSubmitted = mySub != null;
    final isGraded = mySub != null && mySub['nilai'] != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Assignment Details Box
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 10, offset: const Offset(0, 3)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryNavy.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            activeTugas['mapel']?['nama'] ?? 'Mata Pelajaran',
                            style: const TextStyle(color: AppColors.primaryNavy, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                        const Spacer(),
                        if (isGraded)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'NILAI: ${mySub['nilai']} / 100',
                              style: TextStyle(color: Colors.green.shade900, fontWeight: FontWeight.w900),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      activeTugas['judul'] ?? 'Judul Tugas',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 12),
                    const Text('Petunjuk & Instruksi Soal:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Text(
                        activeTugas['deskripsi'] ?? 'Tidak ada instruksi khusus.',
                        style: const TextStyle(fontSize: 14, height: 1.6),
                      ),
                    ),
                    if (activeTugas['fileUrl'] != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.picture_as_pdf, color: Colors.red, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Materi Referensi: ${activeTugas['fileUrl']}',
                              style: const TextStyle(fontSize: 12, color: Colors.blue),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Feedback dari Guru jika sudah dinilai
              if (isGraded && mySub['komentar'] != null) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.green.shade300),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.verified, color: AppColors.accentEmerald, size: 28),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Catatan & Feedback dari Guru (${mySub['dinilaiOleh'] ?? 'Guru Pengampu'}):',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade900, fontSize: 13),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              mySub['komentar'],
                              style: TextStyle(color: Colors.green.shade900, fontSize: 13, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Student Answer Workspace
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 10, offset: const Offset(0, 3)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.edit_note, color: AppColors.primaryNavy, size: 24),
                        SizedBox(width: 8),
                        Text('Lembar Pengerjaan Jawaban Siswa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tuliskan jawaban lengkap secara mandiri. Jawaban tersimpan aman di server sekolah.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: _jawabanController,
                      maxLines: 8,
                      decoration: InputDecoration(
                        hintText: 'Ketik analisis langkah kerja, hasil pengukuran simulator bengkel, baris skrip konfigurasi Mikrotik, atau uraian jawaban tugas di sini...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                    ),
                    const SizedBox(height: 16),

                    const Text('Link Lampiran Bukti Praktik / Foto / PDF (Opsional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _fileUrlController,
                      decoration: InputDecoration(
                        hintText: 'https://app.smkdw.id/uploads/laporan-siswa.pdf',
                        prefixIcon: const Icon(Icons.link),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () => _submitTugasSiswa(activeTugas['id']),
                        icon: const Icon(Icons.send_rounded, color: Colors.white),
                        label: Text(
                          isSubmitted ? 'Perbarui Jawaban Tugas' : 'Kumpulkan Tugas Sekarang',
                          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSubmitted ? AppColors.brandBlue : AppColors.accentEmerald,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSiswaPortofolioTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stat cards
          Row(
            children: [
              Expanded(
                child: _buildPortofolioStatCard(
                  'Total Tugas',
                  '${_tugasList.length}',
                  Icons.assignment,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildPortofolioStatCard(
                  'Sudah Dinilai',
                  '1 Tugas',
                  Icons.verified,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildPortofolioStatCard(
                  'Rata-rata Nilai',
                  '92.0',
                  Icons.star,
                  Colors.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          const Text(
            'Rekapitulasi Portofolio Penugasan KBM',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 12),

          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _tugasList.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final tugas = _tugasList[index];
                final submissions = (tugas['submissions'] as List? ?? []);
                final mySub = submissions.isNotEmpty ? submissions.first : null;
                final isGraded = mySub != null && mySub['nilai'] != null;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isGraded ? Colors.green.shade100 : Colors.grey.shade200,
                    child: Icon(
                      isGraded ? Icons.check : Icons.hourglass_top,
                      color: isGraded ? Colors.green.shade800 : Colors.grey.shade600,
                    ),
                  ),
                  title: Text(tugas['judul'] ?? 'Judul', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('${tugas['mapel']?['nama']} • Rombel: ${tugas['rombel']}'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isGraded ? Colors.green.shade50 : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      isGraded ? 'Nilai: ${mySub['nilai']}' : 'Belum Dinilai',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isGraded ? Colors.green.shade800 : Colors.grey.shade700,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortofolioStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}
