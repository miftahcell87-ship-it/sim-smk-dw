import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/providers/auth_provider.dart';

class CampusMapScreen extends ConsumerStatefulWidget {
  const CampusMapScreen({super.key});

  @override
  ConsumerState<CampusMapScreen> createState() => _CampusMapScreenState();
}

class _CampusMapScreenState extends ConsumerState<CampusMapScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'Semua';

  // Koordinat Sekolah SMK SAS 1 Jakarta
  static const double schoolLat = -6.229728;
  static const double schoolLon = 106.928169;
  static const int schoolGeofenceRadius = 150; // meter

  // Koordinat simulasi pengguna
  double _userLat = -6.229790;
  double _userLon = 106.928210;
  int _distanceToSchool = 28;
  bool _isInRadius = true;
  bool _isLocating = false;

  // Simulasi live tracking bus
  Timer? _busTimer;
  double _bus1Progress = 0.65;
  double _bus2Progress = 0.40;

  final List<Map<String, dynamic>> _campusZones = [
    {
      'id': 'zone-a',
      'kode': 'GEDUNG A',
      'nama': 'Gedung Rektorat & Manajemen',
      'sub': 'Kepala Sekolah, KTU, Keuangan & Server',
      'warna': const Color(0xFF1E3A8A),
      'icon': Icons.admin_panel_settings_outlined,
      'kategori': 'Kantor & TU',
      'lantai': 3,
      'x': 0.50,
      'y': 0.20,
      'ruangan': [
        {'kode': 'A.101', 'nama': 'Ruang Kepala Sekolah', 'lantai': 1, 'pic': 'Drs. H. Ahmad Dahlan, M.Pd.', 'fasilitas': 'Sofa Tamu, AC, Display CCTV, Monitor Supervisi', 'kapasitas': 15, 'status': 'TERBUKA'},
        {'kode': 'A.102', 'nama': 'Kantor Tata Usaha (KTU)', 'lantai': 1, 'pic': 'Dra. Hj. Ratnaningsih', 'fasilitas': '50 Blangko Surat, Komputer Admin, Printer Cetak Ijazah', 'kapasitas': 20, 'status': 'PELAYANAN AKTIF'},
        {'kode': 'A.103', 'nama': 'Loket Pembayaran & Kasir BKU', 'lantai': 1, 'pic': 'Ratna Dewi, S.E., M.M.', 'fasilitas': 'Thermal Printer, EDC BKU, Brankas Kas', 'kapasitas': 10, 'status': 'BUKA'},
        {'kode': 'A.201', 'nama': 'Ruang Rapat Waka Kurikulum & Hubin', 'lantai': 2, 'pic': 'Hendra Wijaya, S.Pd.', 'fasilitas': 'Proyektor Smart Board, Meja Oval 24 Kursi', 'kapasitas': 30, 'status': 'BUKA'},
        {'kode': 'A.301', 'nama': 'Pusat Server CBT & NOC Jaringan', 'lantai': 3, 'pic': 'Dimas Setiawan, S.Kom.', 'fasilitas': 'Server Dell PowerEdge, UPS 10kVA, Mikrotik Core CCR', 'kapasitas': 8, 'status': 'TERBATAS / STERIL'},
      ],
    },
    {
      'id': 'zone-b',
      'kode': 'GEDUNG B',
      'nama': 'Gedung Akademik & Dewan Guru',
      'sub': 'Ruang Guru Terpadu, BK & Teori Rombel',
      'warna': const Color(0xFF7C3AED),
      'icon': Icons.school_outlined,
      'kategori': 'Kelas Teori',
      'lantai': 2,
      'x': 0.78,
      'y': 0.35,
      'ruangan': [
        {'kode': 'B.101', 'nama': 'Ruang Dewan Guru Terpadu', 'lantai': 1, 'pic': 'Eko Prasetyo, S.Pd.', 'fasilitas': 'Loker 50 Guru, WiFi Dedicated, Meja Konsultasi', 'kapasitas': 60, 'status': 'BUKA'},
        {'kode': 'B.102', 'nama': 'Ruang Bimbingan Konseling (BK Privat)', 'lantai': 1, 'pic': 'Dewi Kartika, S.Psi., M.Pd.', 'fasilitas': 'Ruang Konseling Kedap Suara, Sofa Terapi, Lemari Kasus', 'kapasitas': 8, 'status': 'TERSEDIA'},
        {'kode': 'B.103', 'nama': 'Ruang Mediasi Kasus Siswa & Ortu', 'lantai': 1, 'pic': 'Hj. Endang Sulastri, M.Psi.', 'fasilitas': 'Meja Bundar Mediasi, Whiteboard Evaluasi', 'kapasitas': 12, 'status': 'TERSEDIA'},
        {'kode': 'B.201', 'nama': 'Ruang Teori XI TSM 1 & 2', 'lantai': 2, 'pic': 'M. Fadli, S.Pd.', 'fasilitas': 'Smart TV 65 Inch, AC, 36 Meja Kursi Ergonomis', 'kapasitas': 36, 'status': 'KBM BERLANGSUNG'},
        {'kode': 'B.202', 'nama': 'Ruang Teori XI TKJ 1 & 2', 'lantai': 2, 'pic': 'Siti Rahmawati, S.Pd.', 'fasilitas': 'Proyektor Epson, Port LAN per Meja', 'kapasitas': 36, 'status': 'KBM BERLANGSUNG'},
      ],
    },
    {
      'id': 'zone-c',
      'kode': 'GEDUNG C',
      'nama': 'Pusat Kejuruan Bengkel TEFA TSM',
      'sub': 'Bengkel Mesin Motor, Injeksi & Servis Cepat',
      'warna': const Color(0xFFEA580C),
      'icon': Icons.two_wheeler_outlined,
      'kategori': 'Bengkel & Lab',
      'lantai': 1,
      'x': 0.22,
      'y': 0.65,
      'ruangan': [
        {'kode': 'C.01', 'nama': 'Bengkel Mekanik Motor 01', 'lantai': 1, 'pic': 'Joko Purnomo, A.Md.T.', 'fasilitas': '8 Bike Lift Hidrolik, Exhaust Gas Extractor, Kompresor 10HP', 'kapasitas': 40, 'status': 'PRAKTIK TEFA'},
        {'kode': 'C.02', 'nama': 'Bengkel Injeksi & Kelistrikan 02', 'lantai': 1, 'pic': 'Agus Supriyanto, S.T.', 'fasilitas': 'Scanner HIDS Honda/Yamaha, Diagnostic Scanner, Osiloskop', 'kapasitas': 35, 'status': 'PRAKTIK TEFA'},
        {'kode': 'C.03', 'nama': 'Unit Pitstop Servis TEFA Umum', 'lantai': 1, 'pic': 'Tim Vokasi TSM', 'fasilitas': 'Jasa Ganti Oli, Tune-up Motor Siswa & Warga', 'kapasitas': 10, 'status': 'MELAYANI KONSUMEN'},
        {'kode': 'C.04', 'nama': 'Gudang Toolman & Rak Suku Cadang', 'lantai': 1, 'pic': 'Teknisi Joko', 'fasilitas': 'Tool Set Lengkap SST, Oli AHM/Yamalube, Sparepart Fast Moving', 'kapasitas': 6, 'status': 'BUKA'},
      ],
    },
    {
      'id': 'zone-d',
      'kode': 'GEDUNG D',
      'nama': 'Pusat Lab Komputer TKJ & Sains IPAS',
      'sub': 'Lab Cisco, IoT Pemrograman & Lab IPAS',
      'warna': const Color(0xFF0284C7),
      'icon': Icons.computer_outlined,
      'kategori': 'Bengkel & Lab',
      'lantai': 2,
      'x': 0.25,
      'y': 0.35,
      'ruangan': [
        {'kode': 'D.101', 'nama': 'Lab Komputer Cisco & Jaringan TKJ 1', 'lantai': 1, 'pic': 'Rahmat Hidayat, S.T., M.Kom.', 'fasilitas': '36 PC Core i7, 4 Rack Server Cisco, Fusion Splicer Fiber Optic', 'kapasitas': 36, 'status': 'LAB AKTIF'},
        {'kode': 'D.102', 'nama': 'Lab Software & IoT TKJ 2', 'lantai': 1, 'pic': 'Fajar Pratama, S.Kom.', 'fasilitas': '36 PC Core i5, Arduino & ESP32 Kit, 3D Printer Vokasi', 'kapasitas': 36, 'status': 'LAB AKTIF'},
        {'kode': 'D.201', 'nama': 'Lab Praktikum Sains Terapan & IPAS', 'lantai': 2, 'pic': 'Dr. Rina Agustina, M.Si.', 'fasilitas': 'Mikroskop Binokuler, Lemari Asam, Kit Kimia Vokasi K3', 'kapasitas': 32, 'status': 'SIAP PRAKTIK'},
        {'kode': 'D.202', 'nama': 'Ruang Bahan Kimia & Teknisi Laboran', 'lantai': 2, 'pic': 'Arif Maulana, A.Md.', 'fasilitas': 'Safety Shower, Kotak Netralisir, APD Lengkap', 'kapasitas': 6, 'status': 'TERBATAS'},
      ],
    },
    {
      'id': 'zone-e',
      'kode': 'GEDUNG E',
      'nama': 'Perpustakaan Digital, Aula & Masjid',
      'sub': 'Literasi RFID, Graha Pertemuan & Ibadah',
      'warna': const Color(0xFF059669),
      'icon': Icons.local_library_outlined,
      'kategori': 'Fasilitas Umum',
      'lantai': 2,
      'x': 0.75,
      'y': 0.65,
      'ruangan': [
        {'kode': 'E.101', 'nama': 'Perpustakaan Digital RFID', 'lantai': 1, 'pic': 'Nurul Aini, S.I.Pust.', 'fasilitas': 'Katalog 8.500 Buku, PC E-Book, Gate RFID Otomatis', 'kapasitas': 80, 'status': 'BUKA'},
        {'kode': 'E.201', 'nama': 'Auditorium Graha Sasana Sas', 'lantai': 2, 'pic': 'Tim Sarpras', 'fasilitas': 'Panggung Kejuruan, Sound System Line Array, AC Central', 'kapasitas': 500, 'status': 'STANDBY'},
        {'kode': 'E.01', 'nama': 'Masjid Al-Ikhlas SMK SAS', 'lantai': 1, 'pic': 'Dewan Kemakmuran Masjid', 'fasilitas': 'Tempat Wudhu Luas, Karpet Shaf, Sound System Muadzin', 'kapasitas': 400, 'status': 'TERBUKA 24 JAM'},
      ],
    },
    {
      'id': 'zone-f',
      'kode': 'ZONA F',
      'nama': 'Kantin Sehat, UKS & Pos Keamanan',
      'sub': 'Layanan Makanan, Medis Darurat & Gerbang',
      'warna': const Color(0xFFD97706),
      'icon': Icons.fastfood_outlined,
      'kategori': 'Kesehatan & K3',
      'lantai': 1,
      'x': 0.50,
      'y': 0.88,
      'ruangan': [
        {'kode': 'F.01', 'nama': 'Pos Satpam Gerbang Utama', 'lantai': 1, 'pic': 'Supriyadi (Danru)', 'fasilitas': 'Barrier Gate Otomatis, Tap RFID Scanner, CCTV Gerbang', 'kapasitas': 6, 'status': 'SIAGA 24 JAM'},
        {'kode': 'F.02', 'nama': 'Klinik Medis UKS & P3K', 'lantai': 1, 'pic': 'Ns. Fitri Handayani, S.Kep.', 'fasilitas': '4 Bed Pasien, Tabung Oksigen, Tensimeter Digital, Kotak P3K Lengkap', 'kapasitas': 8, 'status': 'SIAGA MEDIS'},
        {'kode': 'F.03', 'nama': 'Kantin Sehat SAS & Kasir Digital', 'lantai': 1, 'pic': 'Bu Sumarsih', 'fasilitas': '8 Stand Tenant Makanan Higienis, Terminal Tap SAS Pay', 'kapasitas': 120, 'status': 'BUKA'},
        {'kode': 'F.04', 'nama': 'SAS Mart & Toko TEFA Vokasi', 'lantai': 1, 'pic': 'Reza Pratama', 'fasilitas': 'Seragam, Jas Praktik, ATK, Souvenir Sekolah, Produk Otomotif', 'kapasitas': 20, 'status': 'BUKA'},
      ],
    },
    {
      'id': 'zone-field',
      'kode': 'AREA LAPANGAN',
      'nama': 'Lapangan Utama & Titik Kumpul Evakuasi',
      'sub': 'Upacara Bendera, Olahraga & Assembly Point 1',
      'warna': const Color(0xFF16A34A),
      'icon': Icons.sports_soccer_outlined,
      'kategori': 'Kesehatan & K3',
      'lantai': 1,
      'x': 0.50,
      'y': 0.50,
      'ruangan': [
        {'kode': 'AP.01', 'nama': 'Titik Kumpul 1 (Assembly Point Utama)', 'lantai': 1, 'pic': 'Tim K3 Satgas Evakuasi', 'fasilitas': 'Area Terbuka Bebas Kabel & Runtuhan, Megaphone Komando', 'kapasitas': 1200, 'status': 'STERIL SIAP PAKAI'},
        {'kode': 'LAP.01', 'nama': 'Lapangan Olahraga & Upacara', 'lantai': 1, 'pic': 'Guru Penjasorkes', 'fasilitas': 'Tiang Bendera Elektrik, Lapangan Basket & Futsal Standar', 'kapasitas': 800, 'status': 'TERSEDIA'},
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _detectLocation();

    // Timer simulasi live bus tracking
    _busTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          _bus1Progress = (_bus1Progress + 0.05) % 1.0;
          _bus2Progress = (_bus2Progress + 0.04) % 1.0;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _busTimer?.cancel();
    super.dispose();
  }

  Future<void> _detectLocation() async {
    setState(() => _isLocating = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 4),
        ).catchError((_) => Position(
          latitude: _userLat,
          longitude: _userLon,
          timestamp: DateTime.now(),
          accuracy: 5,
          altitude: 10,
          altitudeAccuracy: 1,
          heading: 0,
          headingAccuracy: 1,
          speed: 0,
          speedAccuracy: 1,
        ));

        _userLat = position.latitude;
        _userLon = position.longitude;
      }

      _distanceToSchool = Geolocator.distanceBetween(
        _userLat,
        _userLon,
        schoolLat,
        schoolLon,
      ).round();

      _isInRadius = _distanceToSchool <= schoolGeofenceRadius;
    } catch (_) {
      _distanceToSchool = 28;
      _isInRadius = true;
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.map_outlined, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Peta & GIS Kampus SMK SAS'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Deteksi Ulang GPS Saya',
            icon: _isLocating
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location_rounded),
            onPressed: _detectLocation,
          ),
          IconButton(
            tooltip: 'Panduan Denah',
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => _showCampusGuideDialog(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.apartment_rounded), text: 'Denah Kampus 2D'),
            Tab(icon: Icon(Icons.radar_rounded), text: 'Radar GPS Presensi'),
            Tab(icon: Icon(Icons.directions_bus_rounded), text: 'Live Tracking Bus'),
            Tab(icon: Icon(Icons.emergency_rounded), text: 'Evakuasi & K3'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildInteractiveCampusMapTab(),
          _buildGeofenceRadarTab(userName: user?.nama, userRole: user?.role),
          _buildBusLiveTrackingTab(),
          _buildEvacuationMapTab(),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB 1: DENAH KAMPUS 2D INTERAKTIF
  // -------------------------------------------------------------
  Widget _buildInteractiveCampusMapTab() {
    final query = _searchController.text.trim().toLowerCase();
    final filteredZones = _campusZones.where((z) {
      if (_selectedCategory != 'Semua' && z['kategori'] != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      final matchZone = (z['nama'] as String).toLowerCase().contains(query) ||
          (z['kode'] as String).toLowerCase().contains(query);
      final matchRuang = (z['ruangan'] as List<Map<String, dynamic>>).any(
        (r) => (r['nama'] as String).toLowerCase().contains(query) ||
            (r['kode'] as String).toLowerCase().contains(query) ||
            (r['pic'] as String).toLowerCase().contains(query),
      );
      return matchZone || matchRuang;
    }).toList();

    return Column(
      children: [
        // Search & Filter Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Cari gedung, bengkel, lab PC, UKS, ruang BK, toilet...',
                  hintStyle: const TextStyle(fontSize: 13),
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    'Semua',
                    'Bengkel & Lab',
                    'Kelas Teori',
                    'Kantor & TU',
                    'Fasilitas Umum',
                    'Kesehatan & K3',
                  ].map((cat) {
                    final isSel = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: isSel,
                        label: Text(cat, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.w700 : FontWeight.w500)),
                        selectedColor: const Color(0xFF2563EB).withOpacity(0.15),
                        checkmarkColor: const Color(0xFF2563EB),
                        onSelected: (val) => setState(() => _selectedCategory = cat),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        // Visual Spatial Canvas Area
        Expanded(
          child: Stack(
            children: [
              // Canvas Background Grid
              Container(
                color: const Color(0xFF0F172A),
                child: InteractiveViewer(
                  boundaryMargin: const EdgeInsets.all(100),
                  minScale: 0.8,
                  maxScale: 2.5,
                  child: Center(
                    child: Container(
                      width: 900,
                      height: 650,
                      margin: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFF334155), width: 2),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 25, offset: const Offset(0, 10)),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Grid pattern background
                          CustomPaint(
                            size: const Size(900, 650),
                            painter: _CampusGridPainter(),
                          ),

                          // Area Mark: Jalur Jalan Utama & Lapangan
                          Positioned(
                            left: 360,
                            top: 220,
                            child: Container(
                              width: 180,
                              height: 180,
                              decoration: BoxDecoration(
                                color: const Color(0xFF15803D).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.5), width: 1.5),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.sports_soccer, color: Color(0xFF4ADE80), size: 36),
                                  SizedBox(height: 4),
                                  Text(
                                    'LAPANGAN UTAMA\n& UPACARA',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Titik Kumpul 1',
                                    style: TextStyle(color: Color(0xFF86EFAC), fontSize: 9, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Gerbang & Pos Masuk
                          Positioned(
                            left: 380,
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE11D48),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.door_front_door_outlined, color: Colors.white, size: 14),
                                  SizedBox(width: 6),
                                  Text(
                                    'GERBANG UTAMA MASUK & RFID GATE',
                                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Buildings Cards on Canvas
                          ..._campusZones.map((zone) {
                            final isMatch = filteredZones.contains(zone);
                            final leftPos = (zone['x'] as double) * 820 - 75;
                            final topPos = (zone['y'] as double) * 560 - 45;

                            return Positioned(
                              left: leftPos.clamp(10.0, 720.0),
                              top: topPos.clamp(10.0, 520.0),
                              child: Opacity(
                                opacity: isMatch ? 1.0 : 0.25,
                                child: InkWell(
                                  onTap: () => _showZoneDetailBottomSheet(context, zone),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    width: 170,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: (zone['warna'] as Color).withOpacity(0.9),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
                                      boxShadow: [
                                        BoxShadow(
                                          color: (zone['warna'] as Color).withOpacity(0.4),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Icon(zone['icon'] as IconData, color: Colors.white, size: 18),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.black.withOpacity(0.3),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                '${(zone['ruangan'] as List).length} Ruang',
                                                style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          zone['kode'] as String,
                                          style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w700),
                                        ),
                                        Text(
                                          zone['nama'] as String,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, height: 1.2),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Ketuk untuk rincian →',
                                          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 9, fontStyle: FontStyle.italic),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Floating Controls Bar (Bottom Left)
              Positioned(
                bottom: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.pinch_outlined, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Cubit / Zoom untuk perbesar peta • Ketuk gedung untuk rincian fasilitas',
                        style: TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // TAB 2: RADAR GPS PRESENSI & GEOFENCING
  // -------------------------------------------------------------
  Widget _buildGeofenceRadarTab({String? userName, String? userRole}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (userName != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person_pin_circle_rounded, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Target Presensi: $userName • Peran: ${userRole ?? "Civitas Akademika"}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ],
          // Geofence Radar Visualizer Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: _isInRadius
                  ? const LinearGradient(colors: [Color(0xFF065F46), Color(0xFF047857)])
                  : const LinearGradient(colors: [Color(0xFF991B1B), Color(0xFF7F1D1D)]),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: (_isInRadius ? Colors.green : Colors.red).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(_isInRadius ? Icons.radar : Icons.warning_amber_rounded, color: Colors.white, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            _isInRadius ? 'DI DALAM RADIUS PRESENSI' : 'DI LUAR RADIUS SEKOLAH',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$_distanceToSchool meter',
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Animated Radar Target Graphic
                Center(
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withOpacity(0.4), width: 2),
                          ),
                        ),
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const Icon(Icons.school, color: Colors.white, size: 28),
                        Positioned(
                          top: 40,
                          right: 40,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: _isInRadius ? Colors.greenAccent : Colors.amberAccent,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                Text(
                  _isInRadius
                      ? 'Posisi Anda valid untuk presensi mandiri (Absensi Masuk / Pulang)'
                      : 'Mendekatlah ke area gerbang/sekolah (maksimal $schoolGeofenceRadius m) untuk presensi',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.push('/absen-gps'),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Buka Kamera Selfie Presensi'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _isInRadius ? const Color(0xFF065F46) : const Color(0xFF991B1B),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Text('Data Koordinat & Geofence Sekolah', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),

          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE2E8F0))),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildDataRow('Pusat Titik Sekolah', '$schoolLat, $schoolLon'),
                  const Divider(height: 16),
                  _buildDataRow('Koordinat GPS Anda', '$_userLat, $_userLon'),
                  const Divider(height: 16),
                  _buildDataRow('Radius Toleransi Sistem', '$schoolGeofenceRadius meter dari pusat gerbang'),
                  const Divider(height: 16),
                  _buildDataRow('Akurasi GPS Perangkat', 'Tinggi (High Accuracy Assisted GPS)'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB 3: LIVE TRACKING BUS SEKOLAH
  // -------------------------------------------------------------
  Widget _buildBusLiveTrackingTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Live Armada Bus Sekolah', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  Text('Pemantauan posisi shuttle bus antar-jemput siswa', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    CircleAvatar(radius: 4, backgroundColor: Colors.green),
                    SizedBox(width: 6),
                    Text('LIVE GPS', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Bus 01 Card
          _buildShuttleBusCard(
            nama: 'Bus 01 (Isuzu Elf Long)',
            plat: 'B 7102 SAS',
            sopir: 'Pak Tarjo (0812-8899-7711)',
            rute: 'Rute A (Kepanjen - Sumberpucung - Kampus)',
            kapasitas: '19 Kursi (Terisi 17)',
            speed: '34 km/jam',
            eta: '4 Menit lagi tiba',
            progress: _bus1Progress,
            color: const Color(0xFF2563EB),
          ),

          const SizedBox(height: 16),

          // Bus 02 Card
          _buildShuttleBusCard(
            nama: 'Minibus 02 (Toyota HiAce)',
            plat: 'B 7103 SAS',
            sopir: 'Pak Agus Waluyo (0813-7722-3344)',
            rute: 'Rute B (Wagir - Ngajum - Kromengan - Kampus)',
            kapasitas: '15 Kursi (Terisi 14)',
            speed: '28 km/jam',
            eta: '7 Menit lagi tiba',
            progress: _bus2Progress,
            color: const Color(0xFF0D9488),
          ),

          const SizedBox(height: 24),
          const Text('Informasi Halte & Jadwal Jemput', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),

          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE2E8F0))),
            elevation: 0,
            child: Column(
              children: [
                ListTile(
                  leading: const CircleAvatar(backgroundColor: Color(0xFFEFF6FF), child: Icon(Icons.pin_drop, color: Color(0xFF2563EB))),
                  title: const Text('Halte 1: Pertigaan Kepanjen Timur', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Jadwal: 06:15 WIB • Naik: 8 Siswa', style: TextStyle(fontSize: 11)),
                  trailing: const Text('LEWAT', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(backgroundColor: Color(0xFFEFF6FF), child: Icon(Icons.pin_drop, color: Color(0xFF2563EB))),
                  title: const Text('Halte 2: Depan Pasar Sumberpucung', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Jadwal: 06:30 WIB • Naik: 9 Siswa', style: TextStyle(fontSize: 11)),
                  trailing: const Text('MENUJU', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 11)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(backgroundColor: Color(0xFFECFDF5), child: Icon(Icons.school, color: Colors.green)),
                  title: const Text('Tujuan Akhir: Gerbang SMK SAS 1 Jakarta', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Estimasi Kedatangan: 06:48 WIB', style: TextStyle(fontSize: 11)),
                  trailing: const Text('DESTINASI', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShuttleBusCard({
    required String nama,
    required String plat,
    required String sopir,
    required String rute,
    required String kapasitas,
    required String speed,
    required String eta,
    required double progress,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.directions_bus_rounded, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nama, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    Text('$plat • $kapasitas', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(10)),
                child: Text(speed, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(rute, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
          const SizedBox(height: 4),
          Text('Sopir: $sopir', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          const SizedBox(height: 12),

          // Progress line
          Row(
            children: [
              const Text('Start', style: TextStyle(fontSize: 10, color: Colors.grey)),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text('Kampus', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Progress: ${(progress * 100).toInt()}%', style: const TextStyle(fontSize: 11, color: Colors.grey)),
              Text('ETA: $eta', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB 4: JALUR EVAKUASI & TANGGAP DARURAT K3
  // -------------------------------------------------------------
  Widget _buildEvacuationMapTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFB91C1C), Color(0xFF991B1B)]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 6)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.warning_rounded, color: Colors.white, size: 24),
                    SizedBox(width: 8),
                    Text(
                      'PANDUAN TANGGAP DARURAT & K3 SEKOLAH',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Jika terjadi gempa bumi, kebakaran, atau keadaan darurat di sekolah:',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 8),
                const Text(
                  '1. Jangan panik, lindungi kepala dan jauhi kaca gedung.\n2. Ikuti garis hijau jalur evakuasi menuju lapangan utama.\n3. Jangan gunakan lift (jika ada), gunakan tangga darurat.\n4. Berkumpul di Titik Kumpul (Assembly Point) untuk presensi absen keselamatan.',
                  style: TextStyle(color: Colors.white, fontSize: 12, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text('Titik Kumpul Evakuasi Resmi (Assembly Point)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),

          _buildAssemblyPointCard(
            title: 'Titik Kumpul 1: Lapangan Olahraga Utama',
            desc: 'Pusat evakuasi utama rombel kelas X, XI, XII, Dewan Guru & Rektorat',
            capacity: 'Kapasitas: 1.200 Orang (Area Terbuka)',
            status: 'STERIL & BEBAS HAMBATAN',
            icon: Icons.shield_outlined,
            color: const Color(0xFF15803D),
          ),
          const SizedBox(height: 12),

          _buildAssemblyPointCard(
            title: 'Titik Kumpul 2: Area Parkir Timur Vokasi',
            desc: 'Pusat evakuasi darurat bengkel TSM TEFA, Lab Cisco & Kantin',
            capacity: 'Kapasitas: 600 Orang (Akses Gerbang Timur)',
            status: 'TERSEDIA SIAGA',
            icon: Icons.shield_outlined,
            color: const Color(0xFF0369A1),
          ),

          const SizedBox(height: 24),
          const Text('Inventaris Alat Keselamatan K3 Kampus', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildSafetyItemCard(
                  title: 'Tabung APAR',
                  count: '24 Unit',
                  desc: 'Dry Chemical & CO2',
                  icon: Icons.fire_extinguisher_outlined,
                  color: const Color(0xFFDC2626),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSafetyItemCard(
                  title: 'Pilar Hydrant',
                  count: '4 Titik',
                  desc: 'Air Tekanan 8 Bar',
                  icon: Icons.water_drop_outlined,
                  color: const Color(0xFF0284C7),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSafetyItemCard(
                  title: 'Kotak P3K',
                  count: '16 Unit',
                  desc: 'Standar Kemenaker',
                  icon: Icons.medical_services_outlined,
                  color: const Color(0xFF059669),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAssemblyPointCard({
    required String title,
    required String desc,
    required String capacity,
    required String status,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(capacity, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                      child: Text(status, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyItemCard({
    required String title,
    required String count,
    required String desc,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(count, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          Text(desc, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
      ],
    );
  }

  // -------------------------------------------------------------
  // BOTTOM SHEET: DETAIL GEDUNG & FASILITAS
  // -------------------------------------------------------------
  void _showZoneDetailBottomSheet(BuildContext context, Map<String, dynamic> zone) {
    final ruanganList = zone['ruangan'] as List<Map<String, dynamic>>;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.78,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: (zone['warna'] as Color).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(zone['icon'] as IconData, color: zone['warna'] as Color, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(zone['kode'] as String, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                        Text(zone['nama'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
                    child: Text('${zone['lantai']} Lantai', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(zone['sub'] as String, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              const SizedBox(height: 16),
              const Text('Daftar Ruangan & Penanggung Jawab (PIC):', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),

              Expanded(
                child: ListView.builder(
                  itemCount: ruanganList.length,
                  itemBuilder: (context, idx) {
                    final r = ruanganList[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Color(0xFFE2E8F0))),
                      elevation: 0,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(color: (zone['warna'] as Color).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                  child: Text(
                                    r['kode'] as String,
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: zone['warna'] as Color),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(r['nama'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(6)),
                                  child: Text(
                                    r['status'] as String,
                                    style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Penanggung Jawab (PIC): ${r['pic']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                            if (r['fasilitas'] != null) ...[
                              const SizedBox(height: 2),
                              Text('Fasilitas: ${r['fasilitas']}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            ],
                            const SizedBox(height: 4),
                            Text('Kapasitas: ${r['kapasitas']} Orang • Lantai ${r['lantai']}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCampusGuideDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.map, color: Color(0xFF2563EB)),
            SizedBox(width: 8),
            Text('Panduan Sistem GIS Kampus', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fitur yang tersedia dalam Sistem Peta:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('1. Denah Kampus 2D: Rancang bangun digital seluruh gedung sekolah (A s/d F, TEFA, Lab, Rektorat).', style: TextStyle(fontSize: 12)),
            SizedBox(height: 4),
            Text('2. Radar Geofence: Validasi radius presensi 150 meter dari gerbang utama secara real-time.', style: TextStyle(fontSize: 12)),
            SizedBox(height: 4),
            Text('3. Live Bus Tracking: Pantau armada bus sekolah 01 & 02 yang sedang menjemput siswa di rute.', style: TextStyle(fontSize: 12)),
            SizedBox(height: 4),
            Text('4. Jalur Evakuasi K3: Lokasi Titik Kumpul Aman (Assembly Point) dan inventaris APAR/P3K.', style: TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Mengerti')),
        ],
      ),
    );
  }
}

class _CampusGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF334155).withOpacity(0.3)
      ..strokeWidth = 1.0;

    const double step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
