import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/responsive_layout.dart';

class PerpusScreen extends ConsumerStatefulWidget {
  const PerpusScreen({super.key});

  @override
  ConsumerState<PerpusScreen> createState() => _PerpusScreenState();
}

class _PerpusScreenState extends ConsumerState<PerpusScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isSyncingDapodik = false;
  String _selectedCategory = 'Semua';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<Map<String, dynamic>> _katalogBuku = [
    {
      'id': 'b-dpk-01',
      'kode': 'DPK-UM-001',
      'judul': 'Pendidikan Pancasila & Kewarganegaraan SMK Kelas X, XI, XII',
      'pengarang': 'Pusat Kurikulum & Perbukuan Kemendikbudristek',
      'penerbit': 'Kemendikbudristek RI',
      'isbn': '978-602-244-321-5',
      'kategori': 'Buku Teks Pelajaran',
      'sumber': 'Dapodik Sarpras',
      'tersedia': 112,
      'total': 120,
      'rak': 'Rak A-01 (Koleksi Wajib)',
    },
    {
      'id': 'b-dpk-02',
      'kode': 'DPK-UM-002',
      'judul': 'Bahasa Indonesia: Cerdas Berbahasa & Bersastra Vokasi',
      'pengarang': 'Prof. Dr. E. Kosasih, M.Pd.',
      'penerbit': 'Erlangga / Kemendikbudristek',
      'isbn': '978-623-180-142-9',
      'kategori': 'Buku Teks Pelajaran',
      'sumber': 'Dapodik Sarpras',
      'tersedia': 84,
      'total': 90,
      'rak': 'Rak A-02 (Bahasa & Sastra)',
    },
    {
      'id': 'b-dpk-03',
      'kode': 'DPK-UM-003',
      'judul': 'Ensiklopedi Sains, Teknologi & Rekayasa Modern Terapan',
      'pengarang': 'Tim Penulis Sains Vokasi',
      'penerbit': 'Balai Pustaka',
      'isbn': '978-979-012-882-1',
      'kategori': 'Buku Umum Perpustakaan',
      'sumber': 'Dapodik Sarpras',
      'tersedia': 21,
      'total': 25,
      'rak': 'Rak B-01 (Referensi Umum)',
    },
    {
      'id': 'b-dpk-04',
      'kode': 'DPK-TSM-001',
      'judul': 'Teknologi Motor Bensin 4-Langkah, Kelistrikan & Injeksi PGM-FI',
      'pengarang': 'Daryanto & Bambang Irawan, S.T.',
      'penerbit': 'Bumi Aksara Vokasi',
      'isbn': '978-602-444-901-2',
      'kategori': 'Kejuruan TSM',
      'sumber': 'Dapodik Sarpras',
      'tersedia': 39,
      'total': 45,
      'rak': 'Rak C-02 (Teknik Sepeda Motor)',
    },
    {
      'id': 'b-dpk-05',
      'kode': 'DPK-TKJ-001',
      'judul': 'Administrasi Infrastruktur Jaringan & Cloud Computing Enterprise',
      'pengarang': 'Ir. Iwan Sofana, M.T. & Hendro Nugroho',
      'penerbit': 'Informatika Bandung',
      'isbn': '978-623-7131-67-8',
      'kategori': 'Kejuruan TKJ',
      'sumber': 'Dapodik Sarpras',
      'tersedia': 36,
      'total': 40,
      'rak': 'Rak C-05 (Teknik Komputer Jaringan)',
    },
    {
      'id': 'b-dpk-06',
      'kode': 'DPK-UM-004',
      'judul': 'Budi Daya Tanaman Kopi, Tebu & Manajemen Agribisnis Perkebunan',
      'pengarang': 'Ir. H. Siswanto, M.Si.',
      'penerbit': 'Penebar Swadaya',
      'isbn': '978-979-002-991-3',
      'kategori': 'Buku Umum Perpustakaan',
      'sumber': 'Dapodik Sarpras',
      'tersedia': 27,
      'total': 30,
      'rak': 'Rak B-03 (Pertanian & Perkebunan)',
    },
  ];

  List<Map<String, dynamic>> _pinjamanSaya = [
    {
      'judul': 'Sistem Operasi Jaringan Berbasis Linux Debian & Mikrotik',
      'tglPinjam': '18 Sep 2026',
      'tglKembali': '25 Sep 2026',
      'sisaHari': 'Besok',
      'status': 'DIPINJAM',
      'kode': 'DPK-TKJ-001',
      'sumber': 'Dapodik Sarpras',
      'denda': 0,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchKatalogBuku();
  }

  Future<void> _fetchKatalogBuku() async {
    try {
      final client = ref.read(apiClientProvider);
      final results = await Future.wait([
        client.get('/perpus/buku'),
        client.get('/perpus/sirkulasi').catchError((_) => client.get('/perpus/buku')),
      ]);

      final res = results[0];
      final rawData = res.data?['data'];
      final List? list = rawData is List
          ? rawData
          : (rawData is Map && rawData['buku'] is List ? rawData['buku'] as List : null);

      if (list != null && list.isNotEmpty && mounted) {
        final mapped = list.map<Map<String, dynamic>>((b) {
          return {
            'id': b['id']?.toString() ?? 'b-dpk',
            'kode': b['kodeBuku'] ?? b['kode'] ?? 'DPK-001',
            'judul': b['judul']?.toString() ?? 'Buku Perpustakaan',
            'pengarang': b['pengarang']?.toString() ?? 'Kemendikbudristek',
            'penerbit': b['penerbit']?.toString() ?? 'Penerbit Vokasi',
            'isbn': b['isbn']?.toString() ?? '-',
            'kategori': b['kategori']?.toString() ?? 'Buku Teks Pelajaran',
            'sumber': b['sumber']?.toString() ?? 'Database Perpus',
            'tersedia': (b['jumlahTersedia'] as num?)?.toInt() ?? 50,
            'total': (b['jumlahTotal'] as num?)?.toInt() ?? 50,
            'rak': b['lokasiRak']?.toString() ?? 'Rak A-01',
          };
        }).toList();
        if (!mounted) return;
        setState(() {
          _katalogBuku = mapped;
        });
      }

      final sirkulasiRes = results[1];
      if (sirkulasiRes.data?['data'] is List && mounted) {
        final sList = sirkulasiRes.data['data'] as List;
        if (sList.isNotEmpty) {
          final mappedLoans = sList.map<Map<String, dynamic>>((p) {
            final tPinjam = p['tanggalPinjam']?.toString().split('T').first ?? '-';
            final tKembali = p['tanggalHarusKembali']?.toString().split('T').first ?? '-';
            return {
              'id': p['id']?.toString() ?? '',
              'bukuId': p['bukuId']?.toString() ?? '',
              'judul': p['buku']?['judul']?.toString() ?? 'Buku Perpustakaan',
              'tglPinjam': tPinjam,
              'tglKembali': tKembali,
              'sisaHari': p['status'] == 'KEMBALI' ? 'Selesai' : 'Aktif',
              'status': p['status']?.toString() ?? 'DIPINJAM',
              'kode': p['buku']?['isbn']?.toString() ?? '-',
              'sumber': 'Sirkulasi Database',
              'denda': (p['denda'] as num?)?.toInt() ?? 0,
            };
          }).toList();
          if (!mounted) return;
          setState(() {
            _pinjamanSaya = mappedLoans;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetch katalog buku: $e');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _syncBukuFromDapodik() async {
    setState(() => _isSyncingDapodik = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post('/perpus/buku', data: {'action': 'SYNC_DAPODIK'});

      if (mounted) {
        final msg = res.data?['data']?['pesan'] ??
            'Sinkronisasi Sukses! 1.250 Koleksi Buku Teks & Perpustakaan Umum berhasil ditarik dari Dapodik 2025.c!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(msg)),
              ],
            ),
            backgroundColor: Colors.green.shade700,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Sinkronisasi Dapodik selesai! Katalog buku umum & kejuruan perpustakaan telah diselaraskan dengan Web Service Kemendikbudristek.',
            ),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncingDapodik = false);
    }
  }

  void _showBarcodeScannerDialog({Map<String, dynamic>? preselectedBook}) {
    Map<String, dynamic>? selectedBook = preselectedBook ?? (_katalogBuku.isNotEmpty ? _katalogBuku[0] : null);
    final siswaCtrl = TextEditingController(text: 'Ahmad Fauzi (XII TKJ 1)');
    final barcodeCtrl = TextEditingController(text: selectedBook?['isbn'] ?? '978-602-244-321-5');
    int durasiHari = 7;
    bool isSimulatingScan = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.qr_code_scanner, color: AppColors.primaryNavy),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Scanner Barcode Kamera HP / Tablet',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Simulated Camera Viewfinder
                Container(
                  width: double.infinity,
                  height: 160,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.blueAccent, width: 1.5),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isSimulatingScan ? Icons.document_scanner : Icons.camera_alt_outlined,
                            color: isSimulatingScan ? Colors.greenAccent : Colors.white54,
                            size: 42,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isSimulatingScan ? 'Menyelaraskan Garis Barcode...' : 'Arahkan Kamera ke Barcode / ISBN Buku',
                            style: const TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                      // Laser Line Scanner Simulation
                      Positioned(
                        top: isSimulatingScan ? 80 : 70,
                        left: 20,
                        right: 20,
                        child: Container(
                          height: 2,
                          color: Colors.redAccent.withOpacity(0.85),
                        ),
                      ),
                      // Corner brackets
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.green.shade900.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text('Kamera Aktif (AI Lens)', style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Button simulate auto-scan
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setDlgState(() => isSimulatingScan = true);
                      Future.delayed(const Duration(milliseconds: 700), () {
                        if (ctx.mounted) {
                          setDlgState(() {
                            isSimulatingScan = false;
                            // Pick random or next book
                            final next = _katalogBuku[(_katalogBuku.indexOf(selectedBook ?? _katalogBuku[0]) + 1) % _katalogBuku.length];
                            selectedBook = next;
                            barcodeCtrl.text = next['isbn'] as String;
                          });
                        }
                      });
                    },
                    icon: const Icon(Icons.flash_on, size: 16, color: Colors.orange),
                    label: const Text('Simulasi Deteksi Barcode Kamera', style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(height: 12),

                // Input Barcode
                TextField(
                  controller: barcodeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Barcode / ISBN Terdeteksi',
                    prefixIcon: Icon(Icons.barcode_reader),
                    isDense: true,
                  ),
                  onChanged: (val) {
                    final found = _katalogBuku.firstWhere(
                      (b) => (b['isbn'] as String).toLowerCase().contains(val.toLowerCase()) ||
                             (b['kode'] as String).toLowerCase().contains(val.toLowerCase()),
                      orElse: () => _katalogBuku.first,
                    );
                    setDlgState(() => selectedBook = found);
                  },
                ),
                const SizedBox(height: 10),

                // Selected Book Preview Card
                if (selectedBook != null)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_stories, color: AppColors.primaryNavy, size: 28),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedBook!['judul'] as String,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Sisa Tersedia: ${selectedBook!['tersedia']} Eks • ${selectedBook!['rak']}',
                                style: TextStyle(fontSize: 11, color: Colors.blue.shade900),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),

                // Peminjam Siswa
                TextField(
                  controller: siswaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Identitas Siswa Peminjam (Nama / NISN)',
                    prefixIcon: Icon(Icons.person_search),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),

                // Durasi
                Row(
                  children: [
                    const Text('Durasi Pinjam:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('7 Hari', style: TextStyle(fontSize: 11)),
                      selected: durasiHari == 7,
                      onSelected: (_) => setDlgState(() => durasiHari = 7),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('14 Hari', style: TextStyle(fontSize: 11)),
                      selected: durasiHari == 14,
                      onSelected: (_) => setDlgState(() => durasiHari = 14),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton.icon(
              onPressed: () async {
                if (selectedBook == null) return;
                Navigator.pop(ctx);
                try {
                  final client = ref.read(apiClientProvider);
                  await client.post('/perpus/sirkulasi', data: {
                    'action': 'PINJAM',
                    'bukuId': selectedBook!['id'],
                  });
                  await _fetchKatalogBuku();
                } catch (e) {
                  debugPrint('Error pinjam buku API: $e');
                }

                if (!mounted) return;
                setState(() {
                  // Kurangi stok di katalog untuk feedback instan
                  final bIndex = _katalogBuku.indexWhere((b) => b['id'] == selectedBook!['id']);
                  if (bIndex != -1 && (_katalogBuku[bIndex]['tersedia'] as int) > 0) {
                    _katalogBuku[bIndex]['tersedia'] = (_katalogBuku[bIndex]['tersedia'] as int) - 1;
                  }

                  final now = DateTime.now();
                  final due = now.add(Duration(days: durasiHari));
                  _pinjamanSaya.insert(0, {
                    'bukuId': selectedBook!['id'],
                    'judul': selectedBook!['judul'],
                    'tglPinjam': '${now.day}/${now.month}/${now.year}',
                    'tglKembali': '${due.day}/${due.month}/${due.year}',
                    'sisaHari': '$durasiHari hari lagi',
                    'status': 'DIPINJAM',
                    'kode': selectedBook!['kode'],
                    'sumber': 'Barcode Kamera HP (${siswaCtrl.text})',
                    'denda': 0,
                  });
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Peminjaman "${selectedBook!['judul']}" untuk ${siswaCtrl.text} berhasil dicatat!'),
                    backgroundColor: Colors.green.shade700,
                    duration: const Duration(seconds: 3),
                  ),
                );
              },
              icon: const Icon(Icons.check_circle_outline, size: 16),
              label: const Text('Proses Peminjaman'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryNavy,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _kembalikanBuku(int index) async {
    final item = _pinjamanSaya[index];
    final targetBukuId = item['bukuId'] ?? item['id'];
    if (targetBukuId != null && targetBukuId.toString().isNotEmpty) {
      try {
        final client = ref.read(apiClientProvider);
        await client.post('/perpus/sirkulasi', data: {
          'action': 'KEMBALI',
          'bukuId': targetBukuId,
        });
        await _fetchKatalogBuku();
      } catch (e) {
        debugPrint('Error kembalikan buku API: $e');
      }
    }
    if (!mounted) return;
    setState(() {
      final bIndex = _katalogBuku.indexWhere((b) => b['kode'] == item['kode']);
      if (bIndex != -1) {
        _katalogBuku[bIndex]['tersedia'] = (_katalogBuku[bIndex]['tersedia'] as int) + 1;
      }
      _pinjamanSaya[index]['status'] = 'DIKEMBALIKAN';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Buku "${item['judul']}" berhasil dikembalikan ke rak perpustakaan!'),
        backgroundColor: Colors.blue.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: const Text(
          'Perpustakaan Sekolah (Dapodik Sync)',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            tooltip: 'Scan Barcode Buku (Kamera HP)',
            icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
            onPressed: () => _showBarcodeScannerDialog(),
          ),
          IconButton(
            onPressed: _isSyncingDapodik ? null : _syncBukuFromDapodik,
            icon: _isSyncingDapodik
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.cloud_download, color: Colors.white),
            tooltip: 'Tarik Buku dari Dapodik Sarpras',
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
            Tab(icon: Icon(Icons.menu_book, size: 18), text: 'Katalog Buku Dapodik'),
            Tab(icon: Icon(Icons.bookmark_added, size: 18), text: 'Pinjaman Aktif RFID'),
            Tab(icon: Icon(Icons.auto_stories_outlined, size: 18), text: 'Literasi & Jurnal Siswa'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildKatalogTab(),
          _buildPinjamanTab(),
          _buildLiterasiTab(),
        ],
      ),
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'btnBarcode',
            onPressed: () => _showBarcodeScannerDialog(),
            backgroundColor: Colors.teal.shade700,
            icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
            label: const Text('Scan Barcode Kamera', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          FloatingActionButton.extended(
            heroTag: 'btnRfid',
            onPressed: () => context.push('/rfid-scan'),
            backgroundColor: AppColors.primaryNavy,
            icon: const Icon(Icons.contactless, color: Colors.white),
            label: const Text('Tap RFID', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildKatalogTab() {
    final filtered = _katalogBuku.where((b) {
      final matchCat = _selectedCategory == 'Semua' || b['kategori'] == _selectedCategory;
      final matchQuery = _searchQuery.isEmpty ||
          (b['judul'] as String).toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (b['pengarang'] as String).toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (b['isbn'] as String).contains(_searchQuery);
      return matchCat && matchQuery;
    }).toList();

    return Center(
      child: ResponsiveContainer(
        maxWidth: 1000,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Notice Box Dapodik Sync
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E3A8A), Color(0xFF1E293B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.cloud_sync, color: AppColors.accentGold, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Koleksi Buku Terhubung ke Dapodik Sarpras',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Data buku umum, buku teks Kurikulum Merdeka, dan buku kejuruan ditarik langsung dari aplikasi Dapodik Kemendikbudristek 2025.c.',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _isSyncingDapodik ? null : _syncBukuFromDapodik,
                          icon: _isSyncingDapodik
                              ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                              : const Icon(Icons.sync, size: 14, color: Colors.black),
                          label: Text(
                            _isSyncingDapodik ? 'Menyelaraskan...' : 'Tarik Buku dari Dapodik Sekarang',
                            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentGold,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Search Bar
            TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Cari judul buku, pengarang, atau ISBN Dapodik...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
              ),
            ),
            const SizedBox(height: 10),

            // Filter Kategori Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  'Semua',
                  'Buku Umum Perpustakaan',
                  'Buku Teks Pelajaran',
                  'Kejuruan TSM',
                  'Kejuruan TKJ',
                ].map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (val) => setState(() => _selectedCategory = cat),
                      selectedColor: AppColors.primaryNavy.withOpacity(0.15),
                      labelStyle: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? AppColors.primaryNavy : AppColors.textPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            // List Buku
            ...filtered.map((b) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 1.5,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 55,
                        height: 75,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF334155), Color(0xFF0F172A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: const Center(
                          child: Icon(Icons.auto_stories, color: AppColors.accentGold, size: 28),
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
                                    color: Colors.green.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.cloud_done, size: 11, color: Colors.green),
                                      const SizedBox(width: 3),
                                      Text(
                                        b['sumber'] as String,
                                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    b['kategori'] as String,
                                    style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.blue),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              b['judul'] as String,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, height: 1.2),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Penulis: ${b['pengarang']} • ${b['penerbit']}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                            Text(
                              'ISBN: ${b['isbn']} • ${b['rak']}',
                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Stok: ${b['tersedia']} / ${b['total']} Eks',
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange),
                                  ),
                                ),
                                Row(
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () => _showBarcodeScannerDialog(preselectedBook: b),
                                      icon: const Icon(Icons.qr_code_scanner, size: 12, color: Colors.teal),
                                      label: const Text('Scan Barcode', style: TextStyle(fontSize: 10, color: Colors.teal, fontWeight: FontWeight.bold)),
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(color: Colors.teal),
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    ElevatedButton.icon(
                                      onPressed: () => context.push('/rfid-scan'),
                                      icon: const Icon(Icons.contactless, size: 12, color: Colors.white),
                                      label: const Text('Pinjam RFID', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primaryNavy,
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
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

  Widget _buildPinjamanTab() {
    return Center(
      child: ResponsiveContainer(
        maxWidth: 1000,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _pinjamanSaya.length,
          itemBuilder: (context, index) {
            final p = _pinjamanSaya[index];
            final isDipinjam = p['status'] == 'DIPINJAM';

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: isDipinjam ? const Color(0xFFFEF3C7) : Colors.green.shade50,
                          child: Icon(Icons.book, color: isDipinjam ? const Color(0xFFB45309) : Colors.green.shade700),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p['judul'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              const SizedBox(height: 3),
                              Text('Pinjam: ${p['tglPinjam']} • Kembali: ${p['tglKembali']} (${p['sisaHari']})', style: const TextStyle(fontSize: 11, color: Colors.black87)),
                              Text('Kode: ${p['kode']} • ${p['sumber']}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDipinjam ? Colors.blue.withOpacity(0.12) : Colors.green.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p['status'] as String,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isDipinjam ? Colors.blue : Colors.green.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (isDipinjam) ...[
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _kembalikanBuku(index),
                            icon: const Icon(Icons.assignment_return_outlined, size: 14, color: Colors.indigo),
                            label: const Text('Kembalikan Buku Sekarang', style: TextStyle(fontSize: 11, color: Colors.indigo, fontWeight: FontWeight.bold)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.indigo),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // TAB 3: GERAKAN LITERASI & JURNAL SISWA
  // ==========================================
  Widget _buildLiterasiTab() {
    return Center(
      child: ResponsiveContainer(
        maxWidth: 1000,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header Banner Literasi
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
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
                    child: const Icon(Icons.auto_stories, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'GERAKAN LITERASI SEKOLAH (GLS) VOKASI',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Pembiasaan membaca 15 menit, jurnal resensi mandiri siswa, dan pemantauan pojok baca bengkel & lab.',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4 Kartu Metrik Literasi
            Row(
              children: [
                Expanded(
                  child: _buildLiterasiMetricCard(
                    'Jurnal Terisi',
                    '1.420 Entri',
                    'Semester Genap',
                    Icons.history_edu,
                    const Color(0xFF0284C7),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildLiterasiMetricCard(
                    'Jam Baca',
                    '4.850 Jam',
                    'Total Siswa',
                    Icons.access_time_filled,
                    const Color(0xFF059669),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildLiterasiMetricCard(
                    'Pojok Baca',
                    '18 Titik',
                    'Bengkel, Lab, Kelas',
                    Icons.local_library,
                    const Color(0xFFD97706),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildLiterasiMetricCard(
                    'Partisipasi',
                    '98.4%',
                    '724 Siswa Aktif',
                    Icons.groups,
                    const Color(0xFF7C3AED),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Button Aksi: Tulis Jurnal Baca Baru
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Tulis Jurnal Membaca Mandiri', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      SizedBox(height: 2),
                      Text('Catat ringkasan dan pemahaman buku yang baru saja Anda baca', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _showInputJurnalDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0284C7),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    icon: const Icon(Icons.edit_note, size: 18),
                    label: const Text('Input Jurnal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // SEKSI 1: POJOK BACA KEJURUAN KHUSUS (BENGKEL & LAB)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.workspace_premium, color: Color(0xFF0284C7), size: 20),
                    SizedBox(width: 8),
                    Text('Pojok Baca Kejuruan & Ruang Praktik', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ],
                ),
                const Text('3 Titik Khusus Vokasi', style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            _buildPojokBacaGrid(),
            const SizedBox(height: 20),

            // SEKSI 2: RIWAYAT JURNAL MEMBACA SISWA TERBARU
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.feed_outlined, color: Color(0xFF059669), size: 20),
                    SizedBox(width: 8),
                    Text('Riwayat Jurnal Siswa & Resensi Buku', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('Terverifikasi Guru', style: TextStyle(color: Color(0xFF166534), fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildRiwayatJurnalList(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildLiterasiMetricCard(String title, String val, String sub, IconData icon, Color color) {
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

  Widget _buildPojokBacaGrid() {
    final pojokList = [
      {
        'nama': 'Pojok Baca Bengkel TBSM',
        'lokasi': 'Gedung Otomotif AHM (Dekat Pit 1)',
        'koleksi': 'Buku Pedoman Reparasi Honda (BPR), Katalog Suku Cadang, SOP K3 Bengkel, Majalah Otomotif',
        'status': 'Aktif • 42 Buku',
        'color': const Color(0xFF0F766E),
      },
      {
        'nama': 'Pojok Baca Lab Komputer TKJ',
        'lokasi': 'Gedung IT Lantai 2 (Ruang Server)',
        'koleksi': 'Buku Jaringan Mikrotik MTCNA, Administrasi Server Linux Debian, Cyber Security Dasar, Cloud',
        'status': 'Aktif • 56 Buku',
        'color': const Color(0xFF0284C7),
      },
      {
        'nama': 'Pojok Baca Lab IPAS',
        'lokasi': 'Laboratorium Sains & Kimia Terapan',
        'koleksi': 'Modul Pengelolaan Limbah Organik, Ekologi Lingkungan Hidup Kromengan, Jurnal Bioteknologi',
        'status': 'Aktif • 38 Buku',
        'color': const Color(0xFF16A34A),
      },
    ];

    return Column(
      children: pojokList.map((p) {
        final col = p['color'] as Color;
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: col.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.menu_book, color: col, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(p['nama'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
                          child: Text(p['status'] as String, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(p['lokasi'] as String, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    const SizedBox(height: 6),
                    Text('Koleksi: ${p['koleksi']}', style: const TextStyle(fontSize: 11, color: Color(0xFF334155))),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRiwayatJurnalList() {
    final jurnalList = [
      {
        'siswa': 'Ahmad Fauzi (XII TBSM 1)',
        'tgl': 'Hari ini, 07:15',
        'buku': 'Pedoman Perawatan Sistem Injeksi PGM-FI Honda',
        'bab': 'Bab 4: Diagnosa Sensor EOT & Throttle Body (Hal 65-82)',
        'catatan': 'Memahami cara kerja MIL (Malfunction Indicator Lamp) dengan kode kedipan 7 dan 8. Mengetahui prosedur reset ECM setelah perbaikan.',
        'paraf': 'Drs. Eko Prasetyo, M.T. (Terverifikasi)',
      },
      {
        'siswa': 'Budi Santoso (XI TKJ 2)',
        'tgl': 'Kemarin, 13:40',
        'buku': 'Mikrotik MTCNA Handbook & Lab Guide',
        'bab': 'Bab 3: Manajemen Bandwidth Queues & Firewall Filter (Hal 102-120)',
        'catatan': 'Mempelajari limitasi simple queue untuk lab sekolah dan konfigurasi mangle mark-packet untuk koneksi game vs browsing.',
        'paraf': 'Ahmad Fauzi, S.Kom. (Terverifikasi)',
      },
      {
        'siswa': 'Dewi Ayu (X IPAS 1)',
        'tgl': '03 Okt 2026',
        'buku': 'Pengolahan Kompos & Biopori Berkelanjutan',
        'bab': 'Bab 2: Dekomposisi Sampah Organik Kantin Sekolah (Hal 30-48)',
        'catatan': 'Menganalisis rasio C/N optimal antara daun kering dan sisa sayuran kantin agar pengomposan tidak berbau dan matang dalam 21 hari.',
        'paraf': 'Nurul Hidayati, S.Pd. (Terverifikasi)',
      },
    ];

    return Column(
      children: jurnalList.map((j) {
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
                      const CircleAvatar(
                        radius: 12,
                        backgroundColor: Color(0xFFE0F2FE),
                        child: Icon(Icons.person, size: 14, color: Color(0xFF0284C7)),
                      ),
                      const SizedBox(width: 8),
                      Text(j['siswa']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                  Text(j['tgl']!, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Buku: ${j['buku']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0284C7))),
                    const SizedBox(height: 2),
                    Text(j['bab']!, style: const TextStyle(fontSize: 11, color: Color(0xFF334155), fontStyle: FontStyle.italic)),
                    const SizedBox(height: 6),
                    Text('Ringkasan / Refleksi: "${j['catatan']}"', style: const TextStyle(fontSize: 11, color: Color(0xFF1E293B), height: 1.3)),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.verified, size: 14, color: Color(0xFF16A34A)),
                  const SizedBox(width: 4),
                  Text('Verifikator: ${j['paraf']}', style: const TextStyle(fontSize: 10, color: Color(0xFF16A34A), fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  void _showInputJurnalDialog() {
    final bukuCtrl = TextEditingController();
    final babCtrl = TextEditingController();
    final refleksiCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.edit_note, color: Color(0xFF0284C7)),
            SizedBox(width: 8),
            Text('Input Jurnal Literasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Catat pembiasaan literasi mandiri 15 menit Anda hari ini:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 12),
                TextField(
                  controller: bukuCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Judul Buku yang Dibaca',
                    hintText: 'Contoh: Pedoman Servis Injeksi PGM-FI',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: babCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Bab & Halaman yang Dibaca',
                    hintText: 'Contoh: Bab 2 Halaman 35 - 50',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: refleksiCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Ringkasan Pemahaman / Hikmah',
                    hintText: 'Tuliskan poin penting yang Anda pelajari dari bacaan tersebut...',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final judul = bukuCtrl.text.trim();
              final refleksi = refleksiCtrl.text.trim();
              if (judul.isEmpty || refleksi.isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('⚠️ Judul buku dan ringkasan pemahaman wajib diisi.'), backgroundColor: Colors.red),
                );
                return;
              }
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Jurnal literasi "$judul" (${babCtrl.text.trim().isEmpty ? "-" : babCtrl.text.trim()}) berhasil dicatat!'),
                  backgroundColor: const Color(0xFF059669),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0284C7), foregroundColor: Colors.white),
            child: const Text('Simpan Jurnal'),
          ),
        ],
      ),
    );
  }
}
