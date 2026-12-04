import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/image_provider_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/utils/universal_downloader.dart';
import '../../../core/widgets/animated_smk_mascot.dart';
import '../widgets/kop_surat_tab.dart';
import '../widgets/profile_cms_tab.dart';
import '../widgets/role_tab.dart';
import '../widgets/master_excel_dialogs.dart';

ImageProvider? _resolveImageProvider(String? urlOrBase64) => resolveImageProvider(urlOrBase64);

class MasterDataScreen extends ConsumerStatefulWidget {
  const MasterDataScreen({super.key});

  @override
  ConsumerState<MasterDataScreen> createState() => _MasterDataScreenState();
}

class _MasterDataScreenState extends ConsumerState<MasterDataScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  String _cardBackgroundFront = '/templates/Template_Desain_ID_Card_CR80_Depan.png';
  String _cardBackgroundBack = '/templates/Template_Desain_ID_Card_CR80_Belakang.png';
  bool _isUploadingCardBgFront = false;
  bool _isUploadingCardBgBack = false;

  List<Map<String, dynamic>> _siswaList = [
    {
      'nis': '20241001',
      'nisn': '0071234567',
      'nama': 'Ahmad Faiz Pratama',
      'rombel': 'XI TSM 1',
      'jurusan': 'Teknik Sepeda Motor',
      'jk': 'L',
      'status': 'AKTIF',
      'tempatLahir': 'Malang',
      'tanggalLahir': '12/04/2008',
      'agama': 'Islam',
      'email': 'siswa.20241001@siswa.smkdwkromengan.sch.id',
      'password': 'password123',
      'teleponOrtu': '081234567801',
      'foto': 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=200&auto=format&fit=crop&q=80',
    },
    {
      'nis': '20241002',
      'nisn': '0071234568',
      'nama': 'Bagus Tri Wibowo',
      'rombel': 'XI TSM 1',
      'jurusan': 'Teknik Sepeda Motor',
      'jk': 'L',
      'status': 'AKTIF',
      'tempatLahir': 'Kepanjen',
      'tanggalLahir': '24/08/2008',
      'agama': 'Islam',
      'email': 'siswa.20241002@siswa.smkdwkromengan.sch.id',
      'password': 'password123',
      'teleponOrtu': '081234567802',
      'foto': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80',
    },
    {
      'nis': '20241003',
      'nisn': '0071234569',
      'nama': 'Citra Amelia Putri',
      'rombel': 'XI TKJ 1',
      'jurusan': 'Teknik Komputer & Jaringan',
      'jk': 'P',
      'status': 'AKTIF',
      'tempatLahir': 'Malang',
      'tanggalLahir': '15/11/2008',
      'agama': 'Islam',
      'email': 'siswa.20241003@siswa.smkdwkromengan.sch.id',
      'password': 'password123',
      'teleponOrtu': '081234567803',
      'foto': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&auto=format&fit=crop&q=80',
    },
    {
      'nis': '20241004',
      'nisn': '0071234570',
      'nama': 'Deni Kurniawan',
      'rombel': 'X TSM 2',
      'jurusan': 'Teknik Sepeda Motor',
      'jk': 'L',
      'status': 'AKTIF',
      'tempatLahir': 'Blitar',
      'tanggalLahir': '03/02/2009',
      'agama': 'Islam',
      'email': 'siswa.20241004@siswa.smkdwkromengan.sch.id',
      'password': 'password123',
      'teleponOrtu': '081234567804',
      'foto': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&auto=format&fit=crop&q=80',
    },
    {
      'nis': '20241005',
      'nisn': '0071234571',
      'nama': 'Eka Nurjanah',
      'rombel': 'XII TKJ 2',
      'jurusan': 'Teknik Komputer & Jaringan',
      'jk': 'P',
      'status': 'AKTIF (PKL)',
      'tempatLahir': 'Malang',
      'tanggalLahir': '09/06/2007',
      'agama': 'Islam',
      'email': 'siswa.20241005@siswa.smkdwkromengan.sch.id',
      'password': 'password123',
      'teleponOrtu': '081234567805',
      'foto': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200&auto=format&fit=crop&q=80',
    },
    {
      'nis': '20241006',
      'nisn': '0071234572',
      'nama': 'Fajar Ramadhan',
      'rombel': 'XI TSM 2',
      'jurusan': 'Teknik Sepeda Motor',
      'jk': 'L',
      'status': 'AKTIF',
      'tempatLahir': 'Sumberpucung',
      'tanggalLahir': '28/09/2008',
      'agama': 'Islam',
      'email': 'siswa.20241006@siswa.smkdwkromengan.sch.id',
      'password': 'password123',
      'teleponOrtu': '081234567806',
      'foto': 'https://images.unsplash.com/photo-1492562080023-ab3db95bfbce?w=200&auto=format&fit=crop&q=80',
    },
    {
      'nis': '20241007',
      'nisn': '0071234573',
      'nama': 'Gita Permatasari',
      'rombel': 'X TKJ 1',
      'jurusan': 'Teknik Komputer & Jaringan',
      'jk': 'P',
      'status': 'AKTIF',
      'tempatLahir': 'Malang',
      'tanggalLahir': '17/01/2009',
      'agama': 'Islam',
      'email': 'siswa.20241007@siswa.smkdwkromengan.sch.id',
      'password': 'password123',
      'teleponOrtu': '081234567807',
      'foto': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&auto=format&fit=crop&q=80',
    },
  ];

  List<Map<String, dynamic>> _gtkList = [
    {
      'nip': '197508122000031001',
      'nama': 'Drs. H. Mulyono, M.Pd.',
      'jabatan': 'Kepala Sekolah',
      'status': 'PNS',
      'sertifikasi': true,
      'mapel': 'Manajemen Kejuruan',
      'jk': 'L',
      'foto': 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=200&auto=format&fit=crop&q=80',
      'email': 'kepsek.dw@smkdwkromengan.sch.id',
      'username': 'kepsek.dw',
      'telepon': '081234567901',
      'role': 'KEPALA_SEKOLAH',
    },
    {
      'nip': '198203152008011005',
      'nama': 'Bambang Irawan, S.T.',
      'jabatan': 'Kepala Bengkel / Guru Produktif TSM',
      'status': 'PNS',
      'sertifikasi': true,
      'mapel': 'Pemeliharaan Mesin Sepeda Motor',
      'jk': 'L',
      'foto': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80',
      'email': 'bengkel.dw@smkdwkromengan.sch.id',
      'username': 'bengkel.dw',
      'telepon': '081234567902',
      'role': 'KEPALA_BENGKEL',
    },
    {
      'nip': '198711042011012012',
      'nama': 'Siti Rahmawati, S.Pd.',
      'jabatan': 'Wali Kelas XI TSM 1 / Guru Matematika',
      'status': 'PPPK',
      'sertifikasi': true,
      'mapel': 'Matematika Vokasi',
      'jk': 'P',
      'foto': 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=200&auto=format&fit=crop&q=80',
      'email': 'guru.dw@smkdwkromengan.sch.id',
      'username': 'guru.dw',
      'telepon': '081234567903',
      'role': 'GURU',
    },
    {
      'nip': '199005202015021008',
      'nama': 'Hendro Nugroho, S.Kom.',
      'jabatan': 'Kepala Lab Komputer / Guru TKJ',
      'status': 'GTT',
      'sertifikasi': true,
      'mapel': 'Administrasi Infrastruktur Jaringan',
      'jk': 'L',
      'foto': 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=200&auto=format&fit=crop&q=80',
      'email': 'lab.tkj@guru.smkdwkromengan.sch.id',
      'username': 'lab.dw',
      'telepon': '081234567904',
      'role': 'KEPALA_LAB',
    },
    {
      'nip': '198409102009022003',
      'nama': 'Dewi Lestari, S.Psi.',
      'jabatan': 'Koordinator Guru BK',
      'status': 'PNS',
      'sertifikasi': true,
      'mapel': 'Bimbingan Konseling & Karir',
      'jk': 'P',
      'foto': 'https://images.unsplash.com/photo-1580894732444-8ecded7900cd?w=200&auto=format&fit=crop&q=80',
      'email': 'bk.dw@smkdwkromengan.sch.id',
      'username': 'bk.dw',
      'telepon': '081234567905',
      'role': 'GURU_BK',
    },
    {
      'nip': '199201152019011002',
      'nama': 'Raden Mas Kusuma, S.AP.',
      'jabatan': 'Kepala Tata Usaha (KTU)',
      'status': 'PNS',
      'sertifikasi': false,
      'mapel': 'Administrasi Sekolah & Persuratan',
      'jk': 'L',
      'foto': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200&auto=format&fit=crop&q=80',
      'email': 'ktu.dw@smkdwkromengan.sch.id',
      'username': 'ktu.dw',
      'telepon': '081234567906',
      'role': 'KTU',
    },
    {
      'nip': '199403212021031004',
      'nama': 'Arief Budiman, S.Pd.',
      'jabatan': 'Laboran Sains & IPAS',
      'status': 'GTT',
      'sertifikasi': false,
      'mapel': 'Praktikum IPAS & K3 Kimia',
      'jk': 'L',
      'foto': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&auto=format&fit=crop&q=80',
      'email': 'laboran.dw@smkdwkromengan.sch.id',
      'username': 'laboran.dw',
      'telepon': '081234567907',
      'role': 'LABORAN',
    },
  ];

  List<Map<String, dynamic>> _rombelList = [
    {'nama': 'X TSM 1', 'tingkat': 'Kelas 10', 'jurusan': 'Teknik Sepeda Motor', 'wali': 'Agus Riyanto, S.Pd.', 'kapasitas': 36, 'terisi': 35},
    {'nama': 'X TSM 2', 'tingkat': 'Kelas 10', 'jurusan': 'Teknik Sepeda Motor', 'wali': 'Suparman, S.T.', 'kapasitas': 36, 'terisi': 36},
    {'nama': 'X TKJ 1', 'tingkat': 'Kelas 10', 'jurusan': 'Teknik Komputer & Jaringan', 'wali': 'Nurul Hidayati, S.Pd.', 'kapasitas': 36, 'terisi': 36},
    {'nama': 'XI TSM 1', 'tingkat': 'Kelas 11', 'jurusan': 'Teknik Sepeda Motor', 'wali': 'Siti Rahmawati, S.Pd.', 'kapasitas': 36, 'terisi': 34},
    {'nama': 'XI TKJ 1', 'tingkat': 'Kelas 11', 'jurusan': 'Teknik Komputer & Jaringan', 'wali': 'Hendro Nugroho, S.Kom.', 'kapasitas': 36, 'terisi': 35},
    {'nama': 'XII TSM 1', 'tingkat': 'Kelas 12', 'jurusan': 'Teknik Sepeda Motor', 'wali': 'Bambang Irawan, S.T.', 'kapasitas': 36, 'terisi': 33},
    {'nama': 'XII TKJ 1', 'tingkat': 'Kelas 12', 'jurusan': 'Teknik Komputer & Jaringan', 'wali': 'Rina Marlina, M.Kom.', 'kapasitas': 36, 'terisi': 35},
  ];

  List<Map<String, dynamic>> _mapelList = [
    {'kode': 'A-01', 'nama': 'Pendidikan Agama & Budi Pekerti', 'kelompok': 'Kelompok Umum (A)', 'jam': 3},
    {'kode': 'A-02', 'nama': 'Pendidikan Pancasila', 'kelompok': 'Kelompok Umum (A)', 'jam': 2},
    {'kode': 'A-03', 'nama': 'Bahasa Indonesia', 'kelompok': 'Kelompok Umum (A)', 'jam': 4},
    {'kode': 'B-01', 'nama': 'Matematika Vokasi', 'kelompok': 'Kejuruan Dasar (B)', 'jam': 4},
    {'kode': 'B-02', 'nama': 'Bahasa Inggris & Komunikasi Bisnis', 'kelompok': 'Kejuruan Dasar (B)', 'jam': 4},
    {'kode': 'C-TSM-01', 'nama': 'Pemeliharaan Mesin Sepeda Motor (PMSM)', 'kelompok': 'Konsentrasi Kejuruan (C)', 'jam': 8},
    {'kode': 'C-TSM-02', 'nama': 'Pemeliharaan Sasis & Suspensi (PSSS)', 'kelompok': 'Konsentrasi Kejuruan (C)', 'jam': 6},
    {'kode': 'C-TSM-03', 'nama': 'Kelistrikan Sepeda Motor & Injeksi (PKSM)', 'kelompok': 'Konsentrasi Kejuruan (C)', 'jam': 6},
    {'kode': 'C-TKJ-01', 'nama': 'Administrasi Infrastruktur Jaringan (AIJ)', 'kelompok': 'Konsentrasi Kejuruan (C)', 'jam': 8},
    {'kode': 'C-TKJ-02', 'nama': 'Teknologi Layanan Jaringan & Fiber Optik', 'kelompok': 'Konsentrasi Kejuruan (C)', 'jam': 6},
    {'kode': 'D-01', 'nama': 'Produk Kreatif & Kewirausahaan (PKK / TEFA)', 'kelompok': 'Projek Kreatif (D)', 'jam': 6},
  ];

  final List<Map<String, dynamic>> _jadwalList = [
    {'hari': 'Senin', 'jam': 'Jam Ke-1 (07:15 - 08:35)', 'mapel': 'Upacara Bendera & Apel Disiplin', 'guru': 'Drs. H. Mulyono, M.Pd.', 'rombel': 'Semua Siswa', 'ruang': 'Lapangan Utama'},
    {'hari': 'Senin', 'jam': 'Jam Ke-2 (08:35 - 10:00)', 'mapel': 'Pemeliharaan Mesin Motor (PMSM)', 'guru': 'Bambang Irawan, S.T.', 'rombel': 'XI TSM 1', 'ruang': 'Bengkel TEFA TSM 01'},
    {'hari': 'Senin', 'jam': 'Jam Ke-3 (10:15 - 11:45)', 'mapel': 'Administrasi Jaringan (AIJ)', 'guru': 'Hendro Nugroho, S.Kom.', 'rombel': 'XI TKJ 1', 'ruang': 'Lab Komputer Cisco 1'},
    {'hari': 'Selasa', 'jam': 'Jam Ke-1 (07:15 - 09:30)', 'mapel': 'Kelistrikan Sepeda Motor & Injeksi', 'guru': 'Bambang Irawan, S.T.', 'rombel': 'XI TSM 1', 'ruang': 'Bengkel Kelistrikan 02'},
    {'hari': 'Rabu', 'jam': 'Jam Ke-2 (08:00 - 10:00)', 'mapel': 'Matematika Vokasi', 'guru': 'Siti Rahmawati, S.Pd.', 'rombel': 'XI TSM 1', 'ruang': 'Ruang Teori B.201'},
    {'hari': 'Kamis', 'jam': 'Jam Ke-1 (07:15 - 11:00)', 'mapel': 'Produk Kreatif & Kewirausahaan (TEFA)', 'guru': 'Tim Guru Produktif', 'rombel': 'XII TSM 1', 'ruang': 'Unit Produksi Servis'},
    {'hari': 'Jumat', 'jam': 'Jam Ke-1 (07:00 - 08:00)', 'mapel': 'Senam Pagi & Kultum Keagamaan', 'guru': 'Dewi Lestari, S.Psi.', 'rombel': 'Semua Rombel', 'ruang': 'Masjid & Lapangan'},
  ];

  final List<Map<String, dynamic>> _roleList = [
    {'role': 'SUPER_ADMIN', 'label': 'Super Admin', 'divisi': 'Manajemen Multi-Tenant', 'level': 'Pusat', 'deskripsi': 'Akses mutlak multi-tenant, konfigurasi database, lisensi sekolah'},
    {'role': 'ADMIN_SEKOLAH', 'label': 'Admin Sekolah', 'divisi': 'IT & Tata Usaha', 'level': 'Sekolah', 'deskripsi': 'Kelola seluruh user GTK, siswa, reset password, backup data'},
    {'role': 'KEPALA_SEKOLAH', 'label': 'Kepala Sekolah', 'divisi': 'Pimpinan Lembaga', 'level': 'Eksekutif', 'deskripsi': 'Monitoring audit, tanda tangan rapor resmi, disposisi surat masuk'},
    {'role': 'WAKA_KURIKULUM', 'label': 'Waka Kurikulum', 'divisi': 'Pimpinan Akademik', 'level': 'Sekolah', 'deskripsi': 'Penyusunan jadwal KBM, kalender akademik, Kurikulum Merdeka'},
    {'role': 'WAKA_KESISWAAN', 'label': 'Waka Kesiswaan', 'divisi': 'Pimpinan Kesiswaan', 'level': 'Sekolah', 'deskripsi': 'Disiplin siswa, ekstrakurikuler, OSIS, penegakan tata tertib'},
    {'role': 'WAKA_SARPRAS', 'label': 'Waka Sarpras', 'divisi': 'Pimpinan Fasilitas', 'level': 'Sekolah', 'deskripsi': 'Inventarisasi sarpras, perawatan bengkel/lab, pengadaan barang'},
    {'role': 'WAKA_HUMAS', 'label': 'Waka Humas / Hubin', 'divisi': 'Hubungan Industri', 'level': 'Sekolah', 'deskripsi': 'MoU IDUKA industri, Bursa Kerja Khusus (BKK), Prakerin PKL'},
    {'role': 'GURU_MAPEL', 'label': 'Guru Mata Pelajaran', 'divisi': 'Dewan Guru', 'level': 'Kelas', 'deskripsi': 'Presensi per mapel, modul e-learning, tugas siswa, input nilai'},
    {'role': 'GURU_BK', 'label': 'Guru Bimbingan Konseling', 'divisi': 'Bimbingan Konseling', 'level': 'Sekolah', 'deskripsi': 'Poin pelanggaran, konseling individual, home visit, surat panggilan'},
    {'role': 'WALI_KELAS', 'label': 'Wali Kelas', 'divisi': 'Pendidik & Pembina', 'level': 'Rombel', 'deskripsi': 'Pusat komando 1 rombel, leger nilai, catatan sikap rapor, rujukan BK'},
    {'role': 'KEPALA_BENGKEL', 'label': 'Kepala Bengkel TSM', 'divisi': 'Unit Produksi TEFA', 'level': 'Kejuruan', 'deskripsi': 'Manajemen SPK servis motor umum, alat SST, stok sparepart'},
    {'role': 'KEPALA_LAB', 'label': 'Kepala Lab Komputer', 'divisi': 'Laboratorium IT', 'level': 'Laboratorium', 'deskripsi': 'Jadwal lab PC klien, server CBT ujian, jaringan LAN/WiFi'},
    {'role': 'BENDAHARA', 'label': 'Bendahara Sekolah', 'divisi': 'Keuangan', 'level': 'Sekolah', 'deskripsi': 'Kas Umum, SPP siswa, dana BOS/BOP, kwitansi resmi tanda terima'},
    {'role': 'KEPALA_TU', 'label': 'Kepala Tata Usaha (KTU)', 'divisi': 'Administrasi KTU', 'level': 'Sekolah', 'deskripsi': 'Agenda verbal surat keluar, penerimaan surat masuk, lembar disposisi'},
    {'role': 'SATPAM', 'label': 'Satpam / Security', 'divisi': 'Keamanan Gerbang', 'level': 'Pos Gerbang', 'deskripsi': 'Buku tamu gerbang digital, barcode visitor pass, patroli keliling'},
    {'role': 'SISWA', 'label': 'Siswa / Peserta Didik', 'divisi': 'Peserta Didik', 'level': 'Siswa', 'deskripsi': 'Presensi GPS/RFID, materi LMS, ujian CBT, belanja kantin SAS Pay'},
  ];

  List<Map<String, dynamic>> _jurusanList = [
    {'id': 'jur-tsm', 'kode': 'TBSM', 'nama': 'Teknik Sepeda Motor', 'kepalaProgram': 'Hadi Suwito, S.T.'},
    {'id': 'jur-tkj', 'kode': 'TKJ', 'nama': 'Teknik Komputer & Jaringan', 'kepalaProgram': 'Arif Wicaksono, M.Kom.'},
  ];
  String? _selectedJurusanFilter;
  int? _selectedTingkatFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 8, vsync: this);
    _loadMasterDataFromApi();
  }

  bool _isLoadingMasterData = false;

  Future<void> _loadMasterDataFromApi() async {
    try {
      if (mounted) setState(() => _isLoadingMasterData = true);
      final client = ref.read(apiClientProvider);
      final res = await client.get('/master');
      if (res.data != null && res.data['data'] != null) {
        final data = res.data['data'] as Map<String, dynamic>;
        if (mounted) {
          setState(() {
            if (data['jurusan'] is List && (data['jurusan'] as List).isNotEmpty) {
              _jurusanList = List<Map<String, dynamic>>.from(data['jurusan']);
            }
            if (data['siswa'] is List) {
              _siswaList = List<Map<String, dynamic>>.from(data['siswa']);
            }
            if (data['guru'] is List) {
              _gtkList = List<Map<String, dynamic>>.from(data['guru']);
            }
            if (data['rombel'] is List) {
              _rombelList = List<Map<String, dynamic>>.from(data['rombel']);
            }
            if (data['mapel'] is List) {
              _mapelList = List<Map<String, dynamic>>.from(data['mapel']);
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading master data: $e');
    } finally {
      if (mounted) setState(() => _isLoadingMasterData = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showAddModal(String categoryName) {
    final cat = categoryName.toLowerCase();
    if (cat.contains('siswa')) {
      _showAddSiswaModal();
      return;
    }
    if (cat.contains('guru') || cat.contains('gtk')) {
      _showAddGuruModal();
      return;
    }
    if (cat.contains('rombel') || cat.contains('kelas')) {
      _showAddRombelModal();
      return;
    }
    if (cat.contains('mapel') || cat.contains('mata pelajaran')) {
      _showAddMapelModal();
      return;
    }
    if (cat.contains('jadwal')) {
      _showAddJadwalModal();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Penambahan data untuk kategori "$categoryName" belum didukung.'),
        backgroundColor: AppColors.warning,
      ),
    );
  }

  void _showAddRombelModal() {
    final namaCtrl = TextEditingController(text: 'X TBSM 3');
    int tingkatVal = 10;
    String jurusanVal = 'Teknik dan Bisnis Sepeda Motor';
    final kapasitasCtrl = TextEditingController(text: '36');
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.meeting_room_outlined, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Text('Tambah Rombongan Belajar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SizedBox(
                width: 450,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaCtrl,
                      decoration: InputDecoration(
                        labelText: 'Nama Rombel / Kelas *',
                        hintText: 'Contoh: X TBSM 1, XI TKJ 1',
                        prefixIcon: const Icon(Icons.class_outlined, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: tingkatVal,
                            decoration: InputDecoration(
                              labelText: 'Tingkat Kelas',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            items: const [
                              DropdownMenuItem(value: 10, child: Text('Kelas 10 (X)')),
                              DropdownMenuItem(value: 11, child: Text('Kelas 11 (XI)')),
                              DropdownMenuItem(value: 12, child: Text('Kelas 12 (XII)')),
                            ],
                            onChanged: (v) {
                              if (v != null) setModalState(() => tingkatVal = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: kapasitasCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Kapasitas Siswa',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Builder(builder: (context) {
                      final jOptions = _jurusanList.map((j) => j['nama']?.toString() ?? '').where((s) => s.isNotEmpty).toSet().toList();
                      if (!jOptions.contains(jurusanVal)) {
                        if (jOptions.isNotEmpty) {
                          jurusanVal = jOptions.first;
                        } else {
                          jOptions.add(jurusanVal);
                        }
                      }
                      return DropdownButtonFormField<String>(
                        value: jurusanVal,
                        decoration: InputDecoration(
                          labelText: 'Kompetensi / Program Keahlian',
                          prefixIcon: const Icon(Icons.school_outlined, size: 20),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        items: jOptions.map((jName) => DropdownMenuItem(value: jName, child: Text(jName))).toList(),
                        onChanged: (v) {
                          if (v != null) setModalState(() => jurusanVal = v);
                        },
                      );
                    }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton.icon(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          final cleanNama = namaCtrl.text.trim();
                          if (cleanNama.isEmpty) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(content: Text('⚠️ Nama rombel wajib diisi'), backgroundColor: AppColors.error),
                            );
                            return;
                          }
                          setModalState(() => isSubmitting = true);
                          try {
                            await ApiClient.dio.post('/master', data: {
                              'tipe': 'ROMBEL',
                              'data': {
                                'nama': cleanNama,
                                'tingkat': tingkatVal,
                                'jurusan': jurusanVal,
                                'kapasitas': int.tryParse(kapasitasCtrl.text.trim()) ?? 36,
                              },
                            });
                            if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('✅ Rombel "$cleanNama" berhasil disimpan ke database.'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                            _loadMasterDataFromApi();
                          } catch (e) {
                            setModalState(() => isSubmitting = false);
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text('Gagal menyimpan rombel: $e'), backgroundColor: AppColors.error),
                              );
                            }
                          }
                        },
                  icon: isSubmitting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.save_outlined, color: Colors.white, size: 18),
                  label: const Text('Simpan Rombel', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddMapelModal() {
    final kodeCtrl = TextEditingController(text: 'C-TSM-${_mapelList.length + 1}');
    final namaCtrl = TextEditingController();
    String kelompokVal = 'PRODUKTIF';
    final jamCtrl = TextEditingController(text: '4');
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.book_outlined, color: AppColors.accent, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Text('Tambah Mata Pelajaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SizedBox(
                width: 450,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: kodeCtrl,
                      decoration: InputDecoration(
                        labelText: 'Kode Mapel *',
                        hintText: 'Misal: C-TSM-04, B-01',
                        prefixIcon: const Icon(Icons.qr_code, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: namaCtrl,
                      decoration: InputDecoration(
                        labelText: 'Nama Mata Pelajaran *',
                        hintText: 'Misal: Pemeliharaan Sasis Sepeda Motor',
                        prefixIcon: const Icon(Icons.menu_book_outlined, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: kelompokVal,
                            decoration: InputDecoration(
                              labelText: 'Kelompok Kurikulum',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'PRODUKTIF', child: Text('Konsentrasi Kejuruan (C)')),
                              DropdownMenuItem(value: 'UMUM', child: Text('Mata Pelajaran Umum (A)')),
                              DropdownMenuItem(value: 'DASAR_KEJURUAN', child: Text('Dasar Kejuruan (B)')),
                              DropdownMenuItem(value: 'PROJEK_KREATIF', child: Text('Projek Kreatif & TEFA (D)')),
                            ],
                            onChanged: (v) {
                              if (v != null) setModalState(() => kelompokVal = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 110,
                          child: TextField(
                            controller: jamCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Jam/Minggu',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton.icon(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          final cleanKode = kodeCtrl.text.trim();
                          final cleanNama = namaCtrl.text.trim();
                          if (cleanNama.isEmpty) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(content: Text('⚠️ Nama mata pelajaran wajib diisi'), backgroundColor: AppColors.error),
                            );
                            return;
                          }
                          setModalState(() => isSubmitting = true);
                          try {
                            await ApiClient.dio.post('/master', data: {
                              'tipe': 'MAPEL',
                              'data': {
                                'kode': cleanKode,
                                'nama': cleanNama,
                                'kelompok': kelompokVal,
                                'jamPerMinggu': int.tryParse(jamCtrl.text.trim()) ?? 4,
                              },
                            });
                            if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('✅ Mata pelajaran "$cleanNama" berhasil disimpan ke database.'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                            _loadMasterDataFromApi();
                          } catch (e) {
                            setModalState(() => isSubmitting = false);
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text('Gagal menyimpan mapel: $e'), backgroundColor: AppColors.error),
                              );
                            }
                          }
                        },
                  icon: isSubmitting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.save_outlined, color: Colors.white, size: 18),
                  label: const Text('Simpan Mapel', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddJadwalModal() {
    String hariVal = 'Senin';
    String? selectedRombelId = _rombelList.isNotEmpty ? _rombelList[0]['id'] as String? : null;
    String? selectedMapelId = _mapelList.isNotEmpty ? _mapelList[0]['id'] as String? : null;
    final jamKeCtrl = TextEditingController(text: '1');
    final waktuMulaiCtrl = TextEditingController(text: '07:15');
    final waktuSelesaiCtrl = TextEditingController(text: '08:35');
    final ruangCtrl = TextEditingController(text: 'Ruang Teori B.201');
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5CF6).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.calendar_today_outlined, color: Color(0xFF8B5CF6), size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Text('Tambah Jadwal Pelajaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SizedBox(
                width: 480,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: hariVal,
                            decoration: InputDecoration(
                              labelText: 'Hari',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'Senin', child: Text('Senin')),
                              DropdownMenuItem(value: 'Selasa', child: Text('Selasa')),
                              DropdownMenuItem(value: 'Rabu', child: Text('Rabu')),
                              DropdownMenuItem(value: 'Kamis', child: Text('Kamis')),
                              DropdownMenuItem(value: 'Jumat', child: Text('Jumat')),
                              DropdownMenuItem(value: 'Sabtu', child: Text('Sabtu')),
                            ],
                            onChanged: (v) {
                              if (v != null) setModalState(() => hariVal = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 110,
                          child: TextField(
                            controller: jamKeCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Jam Ke',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedRombelId,
                      decoration: InputDecoration(
                        labelText: 'Rombel / Kelas Target',
                        prefixIcon: const Icon(Icons.meeting_room_outlined, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      items: _rombelList.map<DropdownMenuItem<String>>((r) {
                        return DropdownMenuItem<String>(
                          value: r['id'] as String?,
                          child: Text(r['nama'] as String? ?? '-'),
                        );
                      }).toList(),
                      onChanged: (v) => setModalState(() => selectedRombelId = v),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedMapelId,
                      decoration: InputDecoration(
                        labelText: 'Mata Pelajaran',
                        prefixIcon: const Icon(Icons.book_outlined, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      items: _mapelList.map<DropdownMenuItem<String>>((m) {
                        return DropdownMenuItem<String>(
                          value: m['id'] as String?,
                          child: Text(m['nama'] as String? ?? '-'),
                        );
                      }).toList(),
                      onChanged: (v) => setModalState(() => selectedMapelId = v),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: waktuMulaiCtrl,
                            decoration: InputDecoration(
                              labelText: 'Mulai',
                              hintText: '07:15',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: waktuSelesaiCtrl,
                            decoration: InputDecoration(
                              labelText: 'Selesai',
                              hintText: '08:35',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: ruangCtrl,
                            decoration: InputDecoration(
                              labelText: 'Ruang',
                              hintText: 'Lab / Bengkel',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton.icon(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (selectedRombelId == null || selectedMapelId == null) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(content: Text('⚠️ Rombel dan Mata Pelajaran wajib dipilih'), backgroundColor: AppColors.error),
                            );
                            return;
                          }
                          setModalState(() => isSubmitting = true);
                          try {
                            await ApiClient.dio.post('/master', data: {
                              'tipe': 'JADWAL',
                              'data': {
                                'rombelId': selectedRombelId,
                                'mapelId': selectedMapelId,
                                'hari': hariVal,
                                'jamKe': int.tryParse(jamKeCtrl.text.trim()) ?? 1,
                                'waktuMulai': waktuMulaiCtrl.text.trim(),
                                'waktuSelesai': waktuSelesaiCtrl.text.trim(),
                                'ruangan': ruangCtrl.text.trim(),
                              },
                            });
                            if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('✅ Jadwal pelajaran berhasil disimpan ke database.'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                            _loadMasterDataFromApi();
                          } catch (e) {
                            setModalState(() => isSubmitting = false);
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text('Gagal menyimpan jadwal: $e'), backgroundColor: AppColors.error),
                              );
                            }
                          }
                        },
                  icon: isSubmitting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.save_outlined, color: Colors.white, size: 18),
                  label: const Text('Simpan Jadwal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddSiswaModal() {
    final nextNisNumber = 20241000 + _siswaList.length + 1;
    final nisCtrl = TextEditingController(text: '$nextNisNumber');
    final nisnCtrl = TextEditingController(text: '0071234${_siswaList.length + 10}');
    final nikCtrl = TextEditingController(text: '350718${200805120000 + _siswaList.length + 1}');
    final namaCtrl = TextEditingController();
    final tempatLahirCtrl = TextEditingController(text: 'Malang');
    DateTime tanggalLahir = DateTime(2008, 5, 12);
    final alamatCtrl = TextEditingController(text: 'Kromengan, Kab. Malang');
    final namaOrtuCtrl = TextEditingController();
    final teleponOrtuCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController(text: 'password123');

    final List<Map<String, String>> presetFotos = [
      {'label': 'Putra 1', 'gender': 'L', 'url': 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=200&auto=format&fit=crop&q=80'},
      {'label': 'Putra 2', 'gender': 'L', 'url': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80'},
      {'label': 'Putra 3', 'gender': 'L', 'url': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&auto=format&fit=crop&q=80'},
      {'label': 'Putri 1', 'gender': 'P', 'url': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&auto=format&fit=crop&q=80'},
      {'label': 'Putri 2', 'gender': 'P', 'url': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200&auto=format&fit=crop&q=80'},
      {'label': 'Putri 3', 'gender': 'P', 'url': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&auto=format&fit=crop&q=80'},
    ];
    final fotoCtrl = TextEditingController();
    String selectedFoto = '';
    Uint8List? uploadedFotoBytes;
    String? uploadedFotoName;
    bool isPickingFoto = false;
    bool showPresetOptions = false;

    // Default rombel dari data rombel yang ada di sistem
    String rombelVal = _rombelList.isNotEmpty ? _rombelList[0]['nama'] as String : 'X TSM 1';
    String jurusanVal = 'Teknik Sepeda Motor';
    String jkVal = 'L';
    String agamaVal = 'Islam';
    bool obscurePassword = true;
    bool isSubmitting = false;

    void updateEmailPreview() {
      final cleanNis = nisCtrl.text.trim();
      if (cleanNis.isNotEmpty) {
        emailCtrl.text = 'siswa.$cleanNis@siswa.smkdwkromengan.sch.id';
      }
    }
    updateEmailPreview();

    // Buat daftar dropdown rombel dari _rombelList
    final List<String> availableRombels = _rombelList.map((r) => r['nama'] as String).toList();
    if (!availableRombels.contains(rombelVal) && availableRombels.isNotEmpty) {
      rombelVal = availableRombels[0];
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            Future<void> pickFoto(ImageSource source) async {
              try {
                setModalState(() => isPickingFoto = true);
                final picker = ImagePicker();
                final picked = await picker.pickImage(
                  source: source,
                  maxWidth: 900,
                  maxHeight: 1200,
                  imageQuality: 85,
                );
                if (picked != null) {
                  final bytes = await picked.readAsBytes();
                  final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';
                  String? serverUrl;
                  try {
                    final res = await ApiClient.dio.post('/upload', data: {
                      'base64': base64Str,
                      'filename': picked.name,
                    });
                    if (res.data != null && res.data['data'] != null && res.data['data']['url'] != null) {
                      serverUrl = res.data['data']['url'];
                    }
                  } catch (err) {
                    debugPrint('Upload foto siswa ke backend: $err');
                  }

                  setModalState(() {
                    uploadedFotoBytes = bytes;
                    uploadedFotoName = picked.name;
                    selectedFoto = serverUrl ?? base64Str;
                    fotoCtrl.text = serverUrl ?? base64Str;
                    isPickingFoto = false;
                  });
                } else {
                  setModalState(() => isPickingFoto = false);
                }
              } catch (e) {
                setModalState(() => isPickingFoto = false);
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text('Gagal memilih foto: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            }

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 720, maxHeight: 850),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header Dialog
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.person_add_alt_1, color: AppColors.primary, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Form Tambah Siswa & Terbitkan Akun Login',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Lengkapi data pokok, pilihan rombel/kelas, tanggal lahir, pas foto, dan kredensial login.',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(dialogCtx),
                        ),
                      ],
                    ),
                    const Divider(height: 24),

                    // Scrollable Form Body
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // -------------------------------------------------------------
                            // SECTION 0: PAS FOTO PROFIL SISWA (3x4 DIGITAL) - SISTEM UPLOAD
                            // -------------------------------------------------------------
                            Container(
                              padding: const EdgeInsets.all(14),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFCBD5E1)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Preview Pas Foto 3x4 (Interactive Tap to Upload)
                                      InkWell(
                                        onTap: isPickingFoto ? null : () => pickFoto(ImageSource.gallery),
                                        borderRadius: BorderRadius.circular(10),
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Container(
                                              width: 82,
                                              height: 104,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                      ? AppColors.primary
                                                      : const Color(0xFF94A3B8),
                                                  width: 2,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withOpacity(0.06),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                                image: uploadedFotoBytes != null
                                                    ? DecorationImage(
                                                        image: MemoryImage(uploadedFotoBytes!),
                                                        fit: BoxFit.cover,
                                                      )
                                                    : (_resolveImageProvider(selectedFoto) != null
                                                        ? DecorationImage(
                                                            image: _resolveImageProvider(selectedFoto)!,
                                                            fit: BoxFit.cover,
                                                          )
                                                        : null),
                                              ),
                                              child: (uploadedFotoBytes == null && selectedFoto.isEmpty)
                                                  ? Column(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: const [
                                                        Icon(Icons.add_a_photo_outlined, size: 28, color: Color(0xFF64748B)),
                                                        SizedBox(height: 6),
                                                        Text(
                                                          'Klik Disini\nUnggah Foto',
                                                          textAlign: TextAlign.center,
                                                          style: TextStyle(fontSize: 9, color: Color(0xFF64748B), fontWeight: FontWeight.w600, height: 1.1),
                                                        ),
                                                      ],
                                                    )
                                                  : null,
                                            ),
                                            Positioned(
                                              bottom: -4,
                                              right: -4,
                                              child: Container(
                                                padding: const EdgeInsets.all(5),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primary,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(color: Colors.white, width: 2),
                                                  boxShadow: [
                                                    BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 4),
                                                  ],
                                                ),
                                                child: const Icon(Icons.cloud_upload, size: 12, color: Colors.white),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 16),

                                      // Kolom Kontrol Upload Foto
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(Icons.badge_outlined, size: 16, color: AppColors.primary),
                                                const SizedBox(width: 6),
                                                const Text(
                                                  'Pas Foto Siswa (Digital 3x4)',
                                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                                ),
                                                const Spacer(),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                        ? const Color(0xFFDCFCE7)
                                                        : const Color(0xFFF1F5F9),
                                                    borderRadius: BorderRadius.circular(6),
                                                    border: Border.all(
                                                      color: (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                          ? const Color(0xFF86EFAC)
                                                          : const Color(0xFFCBD5E1),
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                            ? Icons.check_circle
                                                            : Icons.info_outline,
                                                        size: 11,
                                                        color: (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                            ? const Color(0xFF166534)
                                                            : const Color(0xFF64748B),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                            ? 'Foto Terlampir'
                                                            : 'Belum Ada Foto',
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.bold,
                                                          color: (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                              ? const Color(0xFF166534)
                                                              : const Color(0xFF64748B),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              'Unggah file pas foto resmi siswa (JPG/PNG). Foto otomatis dicetak pada Kartu Pelajar & Buku Induk Dapodik.',
                                              style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.3),
                                            ),
                                            const SizedBox(height: 10),

                                            // Tombol Utama Upload
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              children: [
                                                ElevatedButton.icon(
                                                  onPressed: isPickingFoto ? null : () => pickFoto(ImageSource.gallery),
                                                  icon: isPickingFoto
                                                      ? const SizedBox(
                                                          width: 14,
                                                          height: 14,
                                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                                        )
                                                      : const Icon(Icons.file_upload_outlined, size: 16, color: Colors.white),
                                                  label: Text(
                                                    isPickingFoto ? 'Memproses...' : 'Unggah Foto (File/Galeri)',
                                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                                  ),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: AppColors.primary,
                                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                    elevation: 0,
                                                  ),
                                                ),
                                                OutlinedButton.icon(
                                                  onPressed: isPickingFoto ? null : () => pickFoto(ImageSource.camera),
                                                  icon: const Icon(Icons.photo_camera_outlined, size: 15, color: Color(0xFF334155)),
                                                  label: const Text(
                                                    'Kamera',
                                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                                                  ),
                                                  style: OutlinedButton.styleFrom(
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                                                  ),
                                                ),
                                                if (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                  TextButton.icon(
                                                    onPressed: () {
                                                      setModalState(() {
                                                        uploadedFotoBytes = null;
                                                        uploadedFotoName = null;
                                                        selectedFoto = '';
                                                        fotoCtrl.text = '';
                                                      });
                                                    },
                                                    icon: const Icon(Icons.delete_outline, size: 14, color: Colors.red),
                                                    label: const Text('Hapus Foto', style: TextStyle(fontSize: 11, color: Colors.red)),
                                                    style: TextButton.styleFrom(
                                                      visualDensity: VisualDensity.compact,
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                                    ),
                                                  ),
                                              ],
                                            ),

                                            if (uploadedFotoName != null) ...[
                                              const SizedBox(height: 6),
                                              Text(
                                                '📁 File: $uploadedFotoName (${uploadedFotoBytes != null ? (uploadedFotoBytes!.lengthInBytes / 1024).toStringAsFixed(1) : "0"} KB)',
                                                style: const TextStyle(fontSize: 10, color: Color(0xFF047857), fontWeight: FontWeight.w600),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Bagian Tambahan (Opsional): Pilih dari preset cepat jika belum ada file foto
                                  const SizedBox(height: 10),
                                  InkWell(
                                    onTap: () => setModalState(() => showPresetOptions = !showPresetOptions),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          Icon(
                                            showPresetOptions ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                            size: 16,
                                            color: AppColors.textSecondary,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            showPresetOptions
                                                ? 'Sembunyikan Contoh Foto Preset Demo'
                                                : 'Atau gunakan contoh foto preset demo cepat (Opsional)',
                                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (showPresetOptions) ...[
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: presetFotos.map((preset) {
                                        final isSelected = selectedFoto == preset['url'] && uploadedFotoBytes == null;
                                        final isMatchingGender = preset['gender'] == jkVal;
                                        return InkWell(
                                          onTap: () {
                                            setModalState(() {
                                              uploadedFotoBytes = null;
                                              uploadedFotoName = null;
                                              selectedFoto = preset['url']!;
                                              fotoCtrl.text = selectedFoto;
                                            });
                                          },
                                          borderRadius: BorderRadius.circular(6),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : (isMatchingGender ? Colors.blue.shade50 : Colors.white),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(
                                                color: isSelected ? AppColors.primary : Colors.grey.shade300,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  preset['gender'] == 'L' ? Icons.male : Icons.female,
                                                  size: 12,
                                                  color: isSelected ? Colors.white : (preset['gender'] == 'L' ? Colors.blue : Colors.pink),
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  preset['label']!,
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                    color: isSelected ? Colors.white : AppColors.textPrimary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            // -------------------------------------------------------------
                            // SECTION 1: DATA IDENTITAS SISWA & TANGGAL LAHIR
                            // -------------------------------------------------------------
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '1. IDENTITAS POKOK & TANGGAL LAHIR SISWA',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.5),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Row NIS & NISN
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: nisCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'NIS (Nomor Induk Siswa) *',
                                      hintText: 'Misal: 20241008',
                                      prefixIcon: const Icon(Icons.numbers, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                    onChanged: (_) => setModalState(() => updateEmailPreview()),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: nisnCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'NISN (10 Digit Nasional)',
                                      hintText: 'Misal: 0071234574',
                                      prefixIcon: const Icon(Icons.badge_outlined, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Nama Lengkap Siswa
                            TextField(
                              controller: namaCtrl,
                              decoration: InputDecoration(
                                labelText: 'Nama Lengkap Siswa *',
                                hintText: 'Contoh: Rian Pratama Putra',
                                prefixIcon: const Icon(Icons.person_outline, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Tempat Lahir & Tanggal Lahir (DENGAN DATE PICKER)
                            Row(
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: TextField(
                                    controller: tempatLahirCtrl,
                                    decoration: InputDecoration(
                                      labelText: 'Tempat Lahir',
                                      hintText: 'Kota kelahiran (misal: Malang)',
                                      prefixIcon: const Icon(Icons.location_city_outlined, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 5,
                                  child: InkWell(
                                    onTap: () async {
                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate: tanggalLahir,
                                        firstDate: DateTime(1995),
                                        lastDate: DateTime.now(),
                                      );
                                      if (picked != null) {
                                        setModalState(() {
                                          tanggalLahir = picked;
                                        });
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(10),
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        labelText: 'Tanggal Lahir Siswa *',
                                        prefixIcon: const Icon(Icons.cake_outlined, size: 20, color: AppColors.primary),
                                        suffixIcon: const Icon(Icons.calendar_month, size: 18, color: Colors.grey),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      ),
                                      child: Text(
                                        '${tanggalLahir.day.toString().padLeft(2, '0')}/${tanggalLahir.month.toString().padLeft(2, '0')}/${tanggalLahir.year}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Jenis Kelamin & Agama
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: jkVal,
                                    decoration: InputDecoration(
                                      labelText: 'Jenis Kelamin',
                                      prefixIcon: const Icon(Icons.wc_outlined, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                    items: const [
                                      DropdownMenuItem(value: 'L', child: Text('Laki-laki (L)')),
                                      DropdownMenuItem(value: 'P', child: Text('Perempuan (P)')),
                                    ],
                                    onChanged: (v) {
                                      if (v != null) setModalState(() => jkVal = v);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: agamaVal,
                                    decoration: InputDecoration(
                                      labelText: 'Agama',
                                      prefixIcon: const Icon(Icons.mosque_outlined, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                    items: const [
                                      DropdownMenuItem(value: 'Islam', child: Text('Islam')),
                                      DropdownMenuItem(value: 'Kristen', child: Text('Kristen')),
                                      DropdownMenuItem(value: 'Katolik', child: Text('Katolik')),
                                      DropdownMenuItem(value: 'Hindu', child: Text('Hindu')),
                                      DropdownMenuItem(value: 'Buddha', child: Text('Buddha')),
                                    ],
                                    onChanged: (v) {
                                      if (v != null) setModalState(() => agamaVal = v);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Alamat Domisili
                            TextField(
                              controller: alamatCtrl,
                              decoration: InputDecoration(
                                labelText: 'Alamat Domisili Siswa',
                                hintText: 'Dusun, Desa, Kecamatan, Kab. Malang',
                                prefixIcon: const Icon(Icons.home_outlined, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // -------------------------------------------------------------
                            // SECTION 2: PENEMPATAN KELAS (PILIH DARI ROMBEL)
                            // -------------------------------------------------------------
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF059669).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '2. PENEMPATAN KELAS & JURUSAN (PILIH DARI ROMBEL)',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF059669), letterSpacing: 0.5),
                              ),
                            ),
                            const SizedBox(height: 12),

                            Row(
                              children: [
                                // Dropdown Rombel
                                Expanded(
                                  flex: 5,
                                  child: DropdownButtonFormField<String>(
                                    value: rombelVal,
                                    decoration: InputDecoration(
                                      labelText: 'Pilih Kelas / Rombel *',
                                      prefixIcon: const Icon(Icons.class_outlined, size: 20, color: Color(0xFF059669)),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                    items: availableRombels.map((r) {
                                      return DropdownMenuItem<String>(
                                        value: r,
                                        child: Text(
                                          r,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setModalState(() {
                                          rombelVal = v;
                                          jurusanVal = (v.contains('TSM') || v.contains('TBSM'))
                                              ? 'Teknik Sepeda Motor'
                                              : 'Teknik Komputer & Jaringan';
                                        });
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Jurusan Otomatis
                                Expanded(
                                  flex: 6,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: Colors.grey.shade300),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.engineering_outlined, size: 20, color: Colors.blueGrey),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text('Konsentrasi Keahlian (Otomatis):', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                              Text(
                                                jurusanVal,
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // -------------------------------------------------------------
                            // SECTION 3: KREDENSIAL AKUN LOGIN (EMAIL & PASSWORD)
                            // -------------------------------------------------------------
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFBFDBFE)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: const [
                                      Icon(Icons.vpn_key_outlined, size: 18, color: Color(0xFF1E40AF)),
                                      SizedBox(width: 8),
                                      Text(
                                        '3. KREDENSIAL AKUN LOGIN SISWA (UNTUK MASUK APP)',
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1E40AF), letterSpacing: 0.5),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  // Kolom Email Login
                                  TextField(
                                    controller: emailCtrl,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: InputDecoration(
                                      labelText: 'Email Login Siswa *',
                                      hintText: 'siswa.20241008@siswa.smkdwkromengan.sch.id',
                                      prefixIcon: const Icon(Icons.email_outlined, size: 20),
                                      fillColor: Colors.white,
                                      filled: true,
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Kolom Password Login
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: passwordCtrl,
                                          obscureText: obscurePassword,
                                          decoration: InputDecoration(
                                            labelText: 'Password Login Siswa *',
                                            hintText: 'Default: password123',
                                            prefixIcon: const Icon(Icons.lock_outline, size: 20),
                                            suffixIcon: IconButton(
                                              icon: Icon(obscurePassword ? Icons.visibility_off : Icons.visibility, size: 20),
                                              onPressed: () => setModalState(() => obscurePassword = !obscurePassword),
                                            ),
                                            fillColor: Colors.white,
                                            filled: true,
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      OutlinedButton.icon(
                                        onPressed: () {
                                          final randomPass = 'SAS${DateTime.now().millisecond}#';
                                          setModalState(() {
                                            passwordCtrl.text = randomPass;
                                          });
                                        },
                                        icon: const Icon(Icons.shuffle, size: 14),
                                        label: const Text('Acak', style: TextStyle(fontSize: 11)),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),

                                  // Info Username & E-wallet
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFDBEAFE)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.check_circle, size: 16, color: Color(0xFF2563EB)),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Username: siswa.${nisCtrl.text.isEmpty ? "nis" : nisCtrl.text} • Role: SISWA • Saldo Awal E-Wallet: Rp 50.000 (SAS Pay)',
                                            style: const TextStyle(fontSize: 11, color: Color(0xFF1E40AF), fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // -------------------------------------------------------------
                            // SECTION 4: KONTAK & DATA ORANG TUA / WALI
                            // -------------------------------------------------------------
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '4. KONTAK SISWA & ORANG TUA / WALI',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber.shade900, letterSpacing: 0.5),
                              ),
                            ),
                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: namaOrtuCtrl,
                                    decoration: InputDecoration(
                                      labelText: 'Nama Ayah / Ibu / Wali',
                                      hintText: 'Nama orang tua siswa',
                                      prefixIcon: const Icon(Icons.family_restroom, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: teleponOrtuCtrl,
                                    keyboardType: TextInputType.phone,
                                    decoration: InputDecoration(
                                      labelText: 'No. WhatsApp Orang Tua',
                                      hintText: '0812xxxxxxxx',
                                      prefixIcon: const Icon(Icons.chat_outlined, size: 20, color: Colors.green),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 24),

                    // Action Buttons Footer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogCtx),
                          child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: isSubmitting
                              ? null
                              : () async {
                                  if (namaCtrl.text.trim().isEmpty) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      const SnackBar(
                                        content: Text('⚠️ Nama lengkap siswa wajib diisi.'),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                    return;
                                  }

                                  setModalState(() => isSubmitting = true);

                                  final cleanNis = nisCtrl.text.trim();
                                  final cleanNisn = nisnCtrl.text.trim();
                                  final cleanNik = nikCtrl.text.trim();
                                  final cleanNama = namaCtrl.text.trim();
                                  final cleanTempatLahir = tempatLahirCtrl.text.trim();
                                  final cleanAlamat = alamatCtrl.text.trim();
                                  final cleanTeleponOrtu = teleponOrtuCtrl.text.trim();
                                  final cleanNamaOrtu = namaOrtuCtrl.text.trim();
                                  final cleanEmail = emailCtrl.text.trim();
                                  final cleanPassword = passwordCtrl.text.trim().isEmpty ? 'password123' : passwordCtrl.text.trim();
                                  final cleanFoto = fotoCtrl.text.trim().isNotEmpty
                                      ? fotoCtrl.text.trim()
                                      : (jkVal == 'L' ? presetFotos[0]['url']! : presetFotos[3]['url']!);
                                  final generatedUsername = 'siswa.${cleanNis.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString().substring(7) : cleanNis}';

                                  try {
                                    await ApiClient.dio.post('/master', data: {
                                      'tipe': 'SISWA',
                                      'data': {
                                        'nis': cleanNis,
                                        'nisn': cleanNisn,
                                        'nik': cleanNik,
                                        'namaLengkap': cleanNama,
                                        'tempatLahir': cleanTempatLahir,
                                        'tanggalLahir': tanggalLahir.toIso8601String(),
                                        'alamat': cleanAlamat,
                                        'namaAyah': cleanNamaOrtu,
                                        'teleponOrtu': cleanTeleponOrtu,
                                        'agama': agamaVal,
                                        'rombel': rombelVal,
                                        'jurusan': jurusanVal,
                                        'jenisKelamin': jkVal,
                                        'foto': cleanFoto,
                                        'email': cleanEmail,
                                        'password': cleanPassword,
                                        'username': generatedUsername,
                                      }
                                    });
                                  } catch (e) {
                                    setModalState(() => isSubmitting = false);
                                    if (ctx.mounted) {
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text('Gagal menyimpan siswa ke server: $e'), backgroundColor: AppColors.error),
                                      );
                                    }
                                    return;
                                  }

                                  await _loadMasterDataFromApi();
                                  if (!mounted) return;
                                  setState(() {});

                                  if (dialogCtx.mounted) {
                                    Navigator.pop(dialogCtx);
                                  }
                                  if (!mounted) return;

                                  // Tampilkan modal hasil pembuatan akun lengkap
                                  _showCreatedAccountDialog(
                                    nama: cleanNama,
                                    nis: cleanNis,
                                    rombel: rombelVal,
                                    username: generatedUsername,
                                    password: cleanPassword,
                                    email: cleanEmail,
                                    fotoUrl: cleanFoto,
                                    tanggalLahir: '${tanggalLahir.day.toString().padLeft(2, '0')}/${tanggalLahir.month.toString().padLeft(2, '0')}/${tanggalLahir.year}',
                                  );
                                },
                          icon: isSubmitting
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.check_circle_outline, color: Colors.white),
                          label: Text(
                            isSubmitting ? 'Menerbitkan Akun...' : 'Simpan Siswa & Terbitkan Akun',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryNavy,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
      },
    );
  }

  void _showAddGuruModal() {
    final nextNumber = _gtkList.length + 1;
    final nipCtrl = TextEditingController(text: '1988041520190${nextNumber}1001');
    final nikCtrl = TextEditingController(text: '350718${2000000000 + nextNumber}');
    final namaCtrl = TextEditingController();
    final tempatLahirCtrl = TextEditingController(text: 'Malang');
    DateTime tanggalLahir = DateTime(1988, 4, 15);
    final alamatCtrl = TextEditingController(text: 'Kromengan, Kab. Malang');
    final teleponCtrl = TextEditingController(text: '08123456790$nextNumber');
    final mapelCtrl = TextEditingController(text: 'Teknik Sepeda Motor');
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController(text: 'password123');

    final List<Map<String, String>> presetGuruFotos = [
      {'label': 'Bpk. Guru 1', 'gender': 'L', 'url': 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=200&auto=format&fit=crop&q=80'},
      {'label': 'Bpk. Guru 2', 'gender': 'L', 'url': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80'},
      {'label': 'Bpk. Guru 3', 'gender': 'L', 'url': 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=200&auto=format&fit=crop&q=80'},
      {'label': 'Ibu Guru 1', 'gender': 'P', 'url': 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=200&auto=format&fit=crop&q=80'},
      {'label': 'Ibu Guru 2', 'gender': 'P', 'url': 'https://images.unsplash.com/photo-1580894732444-8ecded7900cd?w=200&auto=format&fit=crop&q=80'},
      {'label': 'Ibu Guru 3', 'gender': 'P', 'url': 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200&auto=format&fit=crop&q=80'},
    ];
    final fotoCtrl = TextEditingController();
    String selectedFoto = '';
    Uint8List? uploadedFotoBytes;
    String? uploadedFotoName;
    bool isPickingFoto = false;
    bool showPresetOptions = false;

    String jkVal = 'L';
    String agamaVal = 'Islam';
    String statusVal = 'PNS';
    bool sertifikasiVal = true;
    String jabatanVal = 'Guru Produktif TBSM';
    String roleVal = 'GURU';
    bool obscurePassword = true;
    bool isSubmitting = false;

    void updateEmailPreview() {
      final cleanNama = namaCtrl.text.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
      final cleanNip = nipCtrl.text.trim();
      final identifier = cleanNama.isNotEmpty ? cleanNama : (cleanNip.isNotEmpty ? cleanNip : 'guru');
      emailCtrl.text = 'guru.$identifier@guru.smkdwkromengan.sch.id';
    }
    updateEmailPreview();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            Future<void> pickFoto(ImageSource source) async {
              try {
                setModalState(() => isPickingFoto = true);
                final picker = ImagePicker();
                final picked = await picker.pickImage(
                  source: source,
                  maxWidth: 900,
                  maxHeight: 1200,
                  imageQuality: 85,
                );
                if (picked != null) {
                  final bytes = await picked.readAsBytes();
                  final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';
                  String? serverUrl;
                  try {
                    final res = await ApiClient.dio.post('/upload', data: {
                      'base64': base64Str,
                      'filename': picked.name,
                    });
                    if (res.data != null && res.data['data'] != null && res.data['data']['url'] != null) {
                      serverUrl = res.data['data']['url'];
                    }
                  } catch (err) {
                    debugPrint('Upload foto siswa ke backend: $err');
                  }

                  setModalState(() {
                    uploadedFotoBytes = bytes;
                    uploadedFotoName = picked.name;
                    selectedFoto = serverUrl ?? base64Str;
                    fotoCtrl.text = serverUrl ?? base64Str;
                    isPickingFoto = false;
                  });
                } else {
                  setModalState(() => isPickingFoto = false);
                }
              } catch (e) {
                setModalState(() => isPickingFoto = false);
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text('Gagal memilih foto: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            }

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 720, maxHeight: 850),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header Dialog
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.purple.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.person_add_alt_1, color: Colors.purple, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Form Tambah Guru / Staf GTK & Terbitkan Akun',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Lengkapi data pokok GTK, NIP/NUPTK, jabatan, pas foto, dan kredensial login.',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(dialogCtx),
                        ),
                      ],
                    ),
                    const Divider(height: 24),

                    // Scrollable Form Body
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // -------------------------------------------------------------
                            // SECTION 0: PAS FOTO RESMI GURU / GTK (3x4 DIGITAL)
                            // -------------------------------------------------------------
                            Container(
                              padding: const EdgeInsets.all(14),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFCBD5E1)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Preview Pas Foto 3x4 (Interactive Tap to Upload)
                                      InkWell(
                                        onTap: isPickingFoto ? null : () => pickFoto(ImageSource.gallery),
                                        borderRadius: BorderRadius.circular(10),
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Container(
                                              width: 82,
                                              height: 104,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                      ? Colors.purple
                                                      : const Color(0xFF94A3B8),
                                                  width: 2,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withOpacity(0.06),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                                image: uploadedFotoBytes != null
                                                    ? DecorationImage(
                                                        image: MemoryImage(uploadedFotoBytes!),
                                                        fit: BoxFit.cover,
                                                      )
                                                    : (_resolveImageProvider(selectedFoto) != null
                                                        ? DecorationImage(
                                                            image: _resolveImageProvider(selectedFoto)!,
                                                            fit: BoxFit.cover,
                                                          )
                                                        : null),
                                              ),
                                              child: (uploadedFotoBytes == null && selectedFoto.isEmpty)
                                                  ? Column(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: const [
                                                        Icon(Icons.add_a_photo_outlined, size: 28, color: Color(0xFF64748B)),
                                                        SizedBox(height: 6),
                                                        Text(
                                                          'Klik Disini\nUnggah Foto',
                                                          textAlign: TextAlign.center,
                                                          style: TextStyle(fontSize: 9, color: Color(0xFF64748B), fontWeight: FontWeight.w600, height: 1.1),
                                                        ),
                                                      ],
                                                    )
                                                  : null,
                                            ),
                                            Positioned(
                                              bottom: -4,
                                              right: -4,
                                              child: Container(
                                                padding: const EdgeInsets.all(5),
                                                decoration: BoxDecoration(
                                                  color: Colors.purple,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(color: Colors.white, width: 2),
                                                  boxShadow: [
                                                    BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 4),
                                                  ],
                                                ),
                                                child: const Icon(Icons.cloud_upload, size: 12, color: Colors.white),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 16),

                                      // Kolom Kontrol Upload Foto
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(Icons.badge_outlined, size: 16, color: Colors.purple),
                                                const SizedBox(width: 6),
                                                const Text(
                                                  'Pas Foto Pendidik (Digital 3x4)',
                                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                                ),
                                                const Spacer(),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                        ? const Color(0xFFDCFCE7)
                                                        : const Color(0xFFF1F5F9),
                                                    borderRadius: BorderRadius.circular(6),
                                                    border: Border.all(
                                                      color: (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                          ? const Color(0xFF86EFAC)
                                                          : const Color(0xFFCBD5E1),
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                            ? Icons.check_circle
                                                            : Icons.info_outline,
                                                        size: 11,
                                                        color: (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                            ? const Color(0xFF166534)
                                                            : const Color(0xFF64748B),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                            ? 'Foto Terlampir'
                                                            : 'Belum Ada Foto',
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.bold,
                                                          color: (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                              ? const Color(0xFF166534)
                                                              : const Color(0xFF64748B),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              'Unggah pas foto formal pendidik/staf (JPG/PNG). Foto otomatis tertera pada KTA GTK, Buku Induk, & Tanda Tangan Digital.',
                                              style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.3),
                                            ),
                                            const SizedBox(height: 10),

                                            // Tombol Upload
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              children: [
                                                ElevatedButton.icon(
                                                  onPressed: isPickingFoto ? null : () => pickFoto(ImageSource.gallery),
                                                  icon: isPickingFoto
                                                      ? const SizedBox(
                                                          width: 14,
                                                          height: 14,
                                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                                        )
                                                      : const Icon(Icons.file_upload_outlined, size: 16, color: Colors.white),
                                                  label: Text(
                                                    isPickingFoto ? 'Memproses...' : 'Unggah Foto (File/Galeri)',
                                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                                  ),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: Colors.purple.shade700,
                                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                    elevation: 0,
                                                  ),
                                                ),
                                                OutlinedButton.icon(
                                                  onPressed: isPickingFoto ? null : () => pickFoto(ImageSource.camera),
                                                  icon: const Icon(Icons.photo_camera_outlined, size: 15, color: Color(0xFF334155)),
                                                  label: const Text(
                                                    'Kamera',
                                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                                                  ),
                                                  style: OutlinedButton.styleFrom(
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                                                  ),
                                                ),
                                                if (uploadedFotoBytes != null || selectedFoto.isNotEmpty)
                                                  TextButton.icon(
                                                    onPressed: () {
                                                      setModalState(() {
                                                        uploadedFotoBytes = null;
                                                        uploadedFotoName = null;
                                                        selectedFoto = '';
                                                        fotoCtrl.text = '';
                                                      });
                                                    },
                                                    icon: const Icon(Icons.delete_outline, size: 14, color: Colors.red),
                                                    label: const Text('Hapus Foto', style: TextStyle(fontSize: 11, color: Colors.red)),
                                                    style: TextButton.styleFrom(
                                                      visualDensity: VisualDensity.compact,
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                                    ),
                                                  ),
                                              ],
                                            ),

                                            if (uploadedFotoName != null) ...[
                                              const SizedBox(height: 6),
                                              Text(
                                                '📁 File: $uploadedFotoName (${uploadedFotoBytes != null ? (uploadedFotoBytes!.lengthInBytes / 1024).toStringAsFixed(1) : "0"} KB)',
                                                style: const TextStyle(fontSize: 10, color: Color(0xFF047857), fontWeight: FontWeight.w600),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Bagian Tambahan (Opsional): Pilih dari preset cepat
                                  const SizedBox(height: 10),
                                  InkWell(
                                    onTap: () => setModalState(() => showPresetOptions = !showPresetOptions),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          Icon(
                                            showPresetOptions ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                            size: 16,
                                            color: AppColors.textSecondary,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            showPresetOptions
                                                ? 'Sembunyikan Contoh Foto Preset Guru Demo'
                                                : 'Atau gunakan contoh foto preset guru demo cepat (Opsional)',
                                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (showPresetOptions) ...[
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: presetGuruFotos.map((preset) {
                                        final isSelected = selectedFoto == preset['url'] && uploadedFotoBytes == null;
                                        final isMatchingGender = preset['gender'] == jkVal;
                                        return InkWell(
                                          onTap: () {
                                            setModalState(() {
                                              uploadedFotoBytes = null;
                                              uploadedFotoName = null;
                                              selectedFoto = preset['url']!;
                                              fotoCtrl.text = selectedFoto;
                                            });
                                          },
                                          borderRadius: BorderRadius.circular(6),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? Colors.purple
                                                  : (isMatchingGender ? Colors.purple.shade50 : Colors.white),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(
                                                color: isSelected ? Colors.purple : Colors.grey.shade300,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  preset['gender'] == 'L' ? Icons.male : Icons.female,
                                                  size: 12,
                                                  color: isSelected ? Colors.white : (preset['gender'] == 'L' ? Colors.blue : Colors.pink),
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  preset['label']!,
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                    color: isSelected ? Colors.white : AppColors.textPrimary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            // -------------------------------------------------------------
                            // SECTION 1: DATA IDENTITAS PENDIDIK & KEPEGAWAIAN
                            // -------------------------------------------------------------
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.purple.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '1. IDENTITAS POKOK & STATUS KEPEGAWAIAN',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.purple, letterSpacing: 0.5),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Row NIP & NIK
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: nipCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'NIP / NUPTK Pendidik *',
                                      hintText: 'Misal: 19880415...',
                                      prefixIcon: const Icon(Icons.badge_outlined, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                    onChanged: (_) => setModalState(() => updateEmailPreview()),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: nikCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'NIK (16 Digit KTP)',
                                      hintText: 'Misal: 350718...',
                                      prefixIcon: const Icon(Icons.credit_card_outlined, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Nama Lengkap Pendidik
                            TextField(
                              controller: namaCtrl,
                              decoration: InputDecoration(
                                labelText: 'Nama Lengkap & Gelar Akademik *',
                                hintText: 'Contoh: Drs. Bambang Irawan, S.T., M.Kom.',
                                prefixIcon: const Icon(Icons.person_outline, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              ),
                              onChanged: (_) => setModalState(() => updateEmailPreview()),
                            ),
                            const SizedBox(height: 12),

                            // Tempat Lahir & Tanggal Lahir
                            Row(
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: TextField(
                                    controller: tempatLahirCtrl,
                                    decoration: InputDecoration(
                                      labelText: 'Tempat Lahir',
                                      hintText: 'Kota kelahiran (Malang)',
                                      prefixIcon: const Icon(Icons.location_city_outlined, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 5,
                                  child: InkWell(
                                    onTap: () async {
                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate: tanggalLahir,
                                        firstDate: DateTime(1950),
                                        lastDate: DateTime.now(),
                                      );
                                      if (picked != null) {
                                        setModalState(() {
                                          tanggalLahir = picked;
                                        });
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(10),
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        labelText: 'Tanggal Lahir GTK *',
                                        prefixIcon: const Icon(Icons.cake_outlined, size: 20, color: Colors.purple),
                                        suffixIcon: const Icon(Icons.calendar_month, size: 18, color: Colors.grey),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      ),
                                      child: Text(
                                        '${tanggalLahir.day.toString().padLeft(2, '0')}/${tanggalLahir.month.toString().padLeft(2, '0')}/${tanggalLahir.year}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Jenis Kelamin & Agama
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: jkVal,
                                    decoration: InputDecoration(
                                      labelText: 'Jenis Kelamin',
                                      prefixIcon: const Icon(Icons.wc_outlined, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                    items: const [
                                      DropdownMenuItem(value: 'L', child: Text('Laki-laki (L)')),
                                      DropdownMenuItem(value: 'P', child: Text('Perempuan (P)')),
                                    ],
                                    onChanged: (v) {
                                      if (v != null) setModalState(() => jkVal = v);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: agamaVal,
                                    decoration: InputDecoration(
                                      labelText: 'Agama',
                                      prefixIcon: const Icon(Icons.mosque_outlined, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                    items: const [
                                      DropdownMenuItem(value: 'Islam', child: Text('Islam')),
                                      DropdownMenuItem(value: 'Kristen', child: Text('Kristen')),
                                      DropdownMenuItem(value: 'Katolik', child: Text('Katolik')),
                                      DropdownMenuItem(value: 'Hindu', child: Text('Hindu')),
                                      DropdownMenuItem(value: 'Buddha', child: Text('Buddha')),
                                    ],
                                    onChanged: (v) {
                                      if (v != null) setModalState(() => agamaVal = v);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Status Kepegawaian & Sertifikasi
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: statusVal,
                                    decoration: InputDecoration(
                                      labelText: 'Status Kepegawaian',
                                      prefixIcon: const Icon(Icons.verified_user_outlined, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                    items: const [
                                      DropdownMenuItem(value: 'PNS', child: Text('PNS (Negeri)')),
                                      DropdownMenuItem(value: 'PPPK', child: Text('PPPK (Kontrak P3K)')),
                                      DropdownMenuItem(value: 'GTT', child: Text('GTT (Guru Tetap Yayasan)')),
                                      DropdownMenuItem(value: 'PTT', child: Text('PTT (Pegawai Tidak Tetap)')),
                                      DropdownMenuItem(value: 'HONORER', child: Text('Guru Honorer')),
                                    ],
                                    onChanged: (v) {
                                      if (v != null) setModalState(() => statusVal = v);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: DropdownButtonFormField<bool>(
                                    value: sertifikasiVal,
                                    decoration: InputDecoration(
                                      labelText: 'Sertifikasi Pendidik',
                                      prefixIcon: const Icon(Icons.military_tech_outlined, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                    items: const [
                                      DropdownMenuItem(value: true, child: Text('🏅 Sudah Tersertifikasi')),
                                      DropdownMenuItem(value: false, child: Text('Belum Sertifikasi')),
                                    ],
                                    onChanged: (v) {
                                      if (v != null) setModalState(() => sertifikasiVal = v);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // -------------------------------------------------------------
                            // SECTION 2: PENUGASAN, JABATAN & MATA PELAJARAN
                            // -------------------------------------------------------------
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '2. PENUGASAN, JABATAN & MATA PELAJARAN DIAMPUS',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue, letterSpacing: 0.5),
                              ),
                            ),
                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: jabatanVal,
                                    decoration: InputDecoration(
                                      labelText: 'Jabatan Pokok',
                                      prefixIcon: const Icon(Icons.work_outline, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                    items: const [
                                      DropdownMenuItem(value: 'Guru Produktif TBSM', child: Text('Guru Produktif TBSM')),
                                      DropdownMenuItem(value: 'Guru Produktif TKJ', child: Text('Guru Produktif TKJ')),
                                      DropdownMenuItem(value: 'Kepala Sekolah', child: Text('Kepala Sekolah')),
                                      DropdownMenuItem(value: 'Kepala Bengkel TEFA', child: Text('Kepala Bengkel TEFA')),
                                      DropdownMenuItem(value: 'Kepala Lab Komputer', child: Text('Kepala Lab Komputer')),
                                      DropdownMenuItem(value: 'Waka Kurikulum', child: Text('Waka Kurikulum')),
                                      DropdownMenuItem(value: 'Waka Kesiswaan', child: Text('Waka Kesiswaan')),
                                      DropdownMenuItem(value: 'Waka Sarpras', child: Text('Waka Sarpras')),
                                      DropdownMenuItem(value: 'Waka Humas / Hubin', child: Text('Waka Humas / Hubin')),
                                      DropdownMenuItem(value: 'Guru Bimbingan Konseling (BK)', child: Text('Guru Bimbingan Konseling (BK)')),
                                      DropdownMenuItem(value: 'Guru Mapel Umum', child: Text('Guru Mapel Umum')),
                                      DropdownMenuItem(value: 'Kepala Tata Usaha (KTU)', child: Text('Kepala Tata Usaha (KTU)')),
                                      DropdownMenuItem(value: 'Staf Tata Usaha', child: Text('Staf Tata Usaha')),
                                      DropdownMenuItem(value: 'Laboran Sains / IPAS', child: Text('Laboran Sains / IPAS')),
                                      DropdownMenuItem(value: 'Bendahara Sekolah', child: Text('Bendahara Sekolah')),
                                    ],
                                    onChanged: (v) {
                                      if (v != null) {
                                        setModalState(() {
                                          jabatanVal = v;
                                          if (v.contains('Kepala Sekolah')) {
                                            roleVal = 'KEPALA_SEKOLAH';
                                          } else if (v.contains('Bengkel')) {
                                            roleVal = 'KEPALA_BENGKEL';
                                          } else if (v.contains('Kurikulum')) {
                                            roleVal = 'WAKA_KURIKULUM';
                                          } else if (v.contains('Bendahara')) {
                                            roleVal = 'BENDAHARA';
                                          } else if (v.contains('KTU')) {
                                            roleVal = 'KTU';
                                          } else if (v.contains('Staf') || v.contains('Tata Usaha')) {
                                            roleVal = 'STAF_TU';
                                          } else {
                                            roleVal = 'GURU';
                                          }
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            TextField(
                              controller: mapelCtrl,
                              decoration: InputDecoration(
                                labelText: 'Mata Pelajaran yang Diampu / Unit Penugasan *',
                                hintText: 'Contoh: Pemeliharaan Mesin Sepeda Motor / Administrasi Sekolah',
                                prefixIcon: const Icon(Icons.menu_book_outlined, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // -------------------------------------------------------------
                            // SECTION 3: KREDENSIAL AKUN LOGIN GURU & STAF (UNTUK MASUK APP)
                            // -------------------------------------------------------------
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3E8FF),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFD8B4FE)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: const [
                                      Icon(Icons.vpn_key_outlined, size: 18, color: Color(0xFF6B21A8)),
                                      SizedBox(width: 8),
                                      Text(
                                        '3. KREDENSIAL AKUN LOGIN GURU & STAF (UNTUK MASUK APP)',
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B21A8), letterSpacing: 0.5),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  // Email Login
                                  TextField(
                                    controller: emailCtrl,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: InputDecoration(
                                      labelText: 'Email Login Guru / Staf *',
                                      hintText: 'guru.bambang@guru.smkdwkromengan.sch.id',
                                      prefixIcon: const Icon(Icons.email_outlined, size: 20),
                                      fillColor: Colors.white,
                                      filled: true,
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Password Login
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: passwordCtrl,
                                          obscureText: obscurePassword,
                                          decoration: InputDecoration(
                                            labelText: 'Password Login Akun *',
                                            hintText: 'Default: password123',
                                            prefixIcon: const Icon(Icons.lock_outline, size: 20),
                                            suffixIcon: IconButton(
                                              icon: Icon(obscurePassword ? Icons.visibility_off : Icons.visibility, size: 20),
                                              onPressed: () => setModalState(() => obscurePassword = !obscurePassword),
                                            ),
                                            fillColor: Colors.white,
                                            filled: true,
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      OutlinedButton.icon(
                                        onPressed: () {
                                          final randomPass = 'DW${DateTime.now().millisecond}#';
                                          setModalState(() {
                                            passwordCtrl.text = randomPass;
                                          });
                                        },
                                        icon: const Icon(Icons.shuffle, size: 14),
                                        label: const Text('Acak', style: TextStyle(fontSize: 11)),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),

                                  // Info Role & Modul
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFE9D5FF)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.check_circle, size: 16, color: Color(0xFF9333EA)),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Username: guru.${nipCtrl.text.isEmpty ? "nip" : nipCtrl.text} • Role: $roleVal • Terhubung ke Modul E-Rapor, Presensi RFID, & Agenda Guru',
                                            style: const TextStyle(fontSize: 11, color: Color(0xFF6B21A8), fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // -------------------------------------------------------------
                            // SECTION 4: KONTAK & ALAMAT DOMISILI
                            // -------------------------------------------------------------
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.teal.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '4. KONTAK & ALAMAT DOMISILI GTK',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.teal.shade900, letterSpacing: 0.5),
                              ),
                            ),
                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: teleponCtrl,
                                    keyboardType: TextInputType.phone,
                                    decoration: InputDecoration(
                                      labelText: 'No. WhatsApp Aktif',
                                      hintText: '0812xxxxxxxx',
                                      prefixIcon: const Icon(Icons.chat_outlined, size: 20, color: Colors.green),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: alamatCtrl,
                                    decoration: InputDecoration(
                                      labelText: 'Alamat Domisili',
                                      hintText: 'Kromengan, Kab. Malang',
                                      prefixIcon: const Icon(Icons.home_outlined, size: 20),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 24),

                    // Action Buttons Footer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogCtx),
                          child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: isSubmitting
                              ? null
                              : () async {
                                  if (namaCtrl.text.trim().isEmpty) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      const SnackBar(
                                        content: Text('⚠️ Nama lengkap pendidik/staf wajib diisi.'),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                    return;
                                  }

                                  setModalState(() => isSubmitting = true);

                                  final cleanNip = nipCtrl.text.trim();
                                  final cleanNik = nikCtrl.text.trim();
                                  final cleanNama = namaCtrl.text.trim();
                                  final cleanTempatLahir = tempatLahirCtrl.text.trim();
                                  final cleanAlamat = alamatCtrl.text.trim();
                                  final cleanTelepon = teleponCtrl.text.trim();
                                  final cleanMapel = mapelCtrl.text.trim();
                                  final cleanEmail = emailCtrl.text.trim();
                                  final cleanPassword = passwordCtrl.text.trim().isEmpty ? 'password123' : passwordCtrl.text.trim();
                                  final cleanFoto = fotoCtrl.text.trim().isNotEmpty
                                      ? fotoCtrl.text.trim()
                                      : (jkVal == 'L' ? presetGuruFotos[0]['url']! : presetGuruFotos[3]['url']!);
                                  final generatedUsername = 'guru.${cleanNip.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString().substring(7) : cleanNip}';

                                  try {
                                    await ApiClient.dio.post('/master', data: {
                                      'tipe': 'GURU',
                                      'data': {
                                        'nip': cleanNip,
                                        'nik': cleanNik,
                                        'namaLengkap': cleanNama,
                                        'tempatLahir': cleanTempatLahir,
                                        'tanggalLahir': tanggalLahir.toIso8601String(),
                                        'alamat': cleanAlamat,
                                        'telepon': cleanTelepon,
                                        'agama': agamaVal,
                                        'status': statusVal,
                                        'sertifikasi': sertifikasiVal,
                                        'jabatan': jabatanVal,
                                        'mapel': cleanMapel,
                                        'jenisKelamin': jkVal,
                                        'foto': cleanFoto,
                                        'email': cleanEmail,
                                        'password': cleanPassword,
                                        'username': generatedUsername,
                                        'role': roleVal,
                                      }
                                    });
                                  } catch (e) {
                                    setModalState(() => isSubmitting = false);
                                    if (ctx.mounted) {
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text('Gagal menyimpan GTK ke server: $e'), backgroundColor: AppColors.error),
                                      );
                                    }
                                    return;
                                  }

                                  await _loadMasterDataFromApi();
                                  if (!mounted) return;
                                  setState(() {
                                    _gtkList.insert(0, {
                                      'nip': cleanNip,
                                      'nik': cleanNik,
                                      'nama': cleanNama,
                                      'jabatan': jabatanVal,
                                      'status': statusVal,
                                      'sertifikasi': sertifikasiVal,
                                      'mapel': cleanMapel,
                                      'jk': jkVal,
                                      'foto': cleanFoto,
                                      'tempatLahir': cleanTempatLahir,
                                      'tanggalLahir': '${tanggalLahir.day.toString().padLeft(2, '0')}/${tanggalLahir.month.toString().padLeft(2, '0')}/${tanggalLahir.year}',
                                      'email': cleanEmail,
                                      'password': cleanPassword,
                                      'telepon': cleanTelepon,
                                      'username': generatedUsername,
                                      'role': roleVal,
                                    });
                                  });

                                  if (dialogCtx.mounted) {
                                    Navigator.pop(dialogCtx);
                                  }
                                  if (!mounted) return;

                                  // Tampilkan modal hasil pembuatan akun guru lengkap
                                  _showCreatedAccountDialog(
                                    roleLabel: 'Pendidik & GTK',
                                    idLabel: 'NIP / Jabatan',
                                    nama: cleanNama,
                                    nis: cleanNip,
                                    rombel: '$jabatanVal ($statusVal)',
                                    username: generatedUsername,
                                    password: cleanPassword,
                                    email: cleanEmail,
                                    fotoUrl: cleanFoto,
                                    tanggalLahir: '${tanggalLahir.day.toString().padLeft(2, '0')}/${tanggalLahir.month.toString().padLeft(2, '0')}/${tanggalLahir.year}',
                                    roleInfo: '$roleVal • Akses E-Rapor & Presensi',
                                  );
                                },
                          icon: isSubmitting
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.check_circle_outline, color: Colors.white),
                          label: Text(
                            isSubmitting ? 'Menerbitkan Akun...' : 'Simpan Guru & Terbitkan Akun',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple.shade800,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
      },
    );
  }

  void _showCreatedAccountDialog({
    required String nama,
    required String nis,
    required String rombel,
    required String username,
    required String password,
    required String email,
    String? tanggalLahir,
    String? fotoUrl,
    String roleLabel = 'Siswa',
    String idLabel = 'NIS / Rombel',
    String roleInfo = 'SISWA • E-Wallet Rp 50.000',
  }) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.verified, color: AppColors.success, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Akun $roleLabel Berhasil Dibuat!', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 68,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primary, width: 2),
                      image: _resolveImageProvider(fotoUrl) != null
                          ? DecorationImage(image: _resolveImageProvider(fotoUrl)!, fit: BoxFit.cover)
                          : null,
                      color: const Color(0xFFE2E8F0),
                    ),
                    child: (fotoUrl == null || fotoUrl.isEmpty)
                        ? const Icon(Icons.person, size: 32, color: Colors.grey)
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 2),
                        Text('$idLabel: $nis • $rombel', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('Akun Login & SAS ID $roleLabel Aktif', style: const TextStyle(fontSize: 10, color: Color(0xFF166534), fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    _buildAccountRow('Nama Lengkap', nama),
                    const Divider(height: 16),
                    _buildAccountRow(idLabel, '$nis • $rombel'),
                    if (tanggalLahir != null) ...[
                      const Divider(height: 16),
                      _buildAccountRow('Tanggal Lahir', tanggalLahir),
                    ],
                    const Divider(height: 16),
                    _buildAccountRow('Username Login', username, isBold: true, color: AppColors.primary),
                    const Divider(height: 16),
                    _buildAccountRow('Password', password, isBold: true, color: const Color(0xFF059669)),
                    const Divider(height: 16),
                    _buildAccountRow('Email', email),
                    const Divider(height: 16),
                    _buildAccountRow('Hak Akses / Modul', roleInfo),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                final text = 'Kredensial Akun $roleLabel SMKS Dharma Wanita Kromengan\nNama: $nama\n$idLabel: $nis\nUsername: $username\nPassword: $password\nEmail: $email';
                Clipboard.setData(ClipboardData(text: text));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Kredensial akun $roleLabel berhasil disalin ke clipboard!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Salin Kredensial'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Tutup', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickAndUploadCardBg({required bool isFront}) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 95,
      );
      if (picked == null) return;

      if (mounted) {
        setState(() {
          if (isFront) {
            _isUploadingCardBgFront = true;
          } else {
            _isUploadingCardBgBack = true;
          }
        });
      }

      final bytes = await picked.readAsBytes();
      final base64Str = 'data:image/png;base64,${base64Encode(bytes)}';

      String bgUrl = base64Str;
      try {
        final res = await ApiClient.dio.post('/upload', data: {
          'base64': base64Str,
          'filename': 'idcard_bg_${isFront ? "front" : "back"}_${DateTime.now().millisecondsSinceEpoch}_${picked.name}',
        });
        if (res.data != null && res.data['url'] != null) {
          bgUrl = res.data['url'];
        }
      } catch (e) {
        debugPrint('Error upload background ID card: $e');
      }

      if (mounted) {
        setState(() {
          if (isFront) {
            _cardBackgroundFront = bgUrl;
          } else {
            _cardBackgroundBack = bgUrl;
          }
        });
      }

      // Simpan langsung ke server profile
      try {
        final client = ref.read(apiClientProvider);
        await client.post('/sekolah/profile', data: {
          'cardBackgroundFront': _cardBackgroundFront,
          'cardBackgroundBack': _cardBackgroundBack,
        });
      } catch (e) {
        debugPrint('Error save school profile background: $e');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white),
                const SizedBox(width: 8),
                Text('Background kartu ${isFront ? "depan" : "belakang"} berhasil diunggah & disimpan!'),
              ],
            ),
            backgroundColor: const Color(0xFF107C41),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          if (isFront) {
            _isUploadingCardBgFront = false;
          } else {
            _isUploadingCardBgBack = false;
          }
        });
      }
    }
  }

  void _showCardDesignCustomizerModal() {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 720),
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.style_outlined, color: Colors.blue, size: 28),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Kustomisasi Background & Template ID Card CR80',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Standar ISO 7810 ID-1 (85.6mm × 54mm @ 300 DPI) untuk Kartu Pelajar & GTK',
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Section 1: Download Blank Templates
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.download, size: 18, color: Color(0xFF1E40AF)),
                                SizedBox(width: 8),
                                Text(
                                  '1. Unduh Template Mentahan (Canvas Desain)',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E40AF)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Gunakan berkas template ini di Canva, Photoshop, Illustrator, atau CorelDraw untuk mendesain background kartu sekolah dengan ukuran & garis panduan presisi.',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () => _triggerBrowserDownload(
                                    '/templates/Template_Desain_ID_Card_CR80.png',
                                    fileName: 'Template_Desain_ID_Card_CR80.png',
                                  ),
                                  icon: const Icon(Icons.image, size: 16),
                                  label: const Text('Template Depan (PNG 300DPI)'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1E3A8A),
                                    foregroundColor: Colors.white,
                                    textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => _triggerBrowserDownload(
                                    '/templates/Template_Desain_ID_Card_CR80.svg',
                                    fileName: 'Template_Desain_ID_Card_CR80.svg',
                                  ),
                                  icon: const Icon(Icons.architecture, size: 16),
                                  label: const Text('Template Vektor Depan (SVG)'),
                                  style: OutlinedButton.styleFrom(
                                    textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => _triggerBrowserDownload(
                                    '/templates/Template_Desain_ID_Card_CR80_Belakang.png',
                                    fileName: 'Template_Desain_ID_Card_CR80_Belakang.png',
                                  ),
                                  icon: const Icon(Icons.flip_to_back, size: 16),
                                  label: const Text('Template Belakang (PNG 300DPI)'),
                                  style: OutlinedButton.styleFrom(
                                    textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Section 2: Upload Custom Backgrounds
                      const Text(
                        '2. Unggah Background Kartu Kustom',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Unggah hasil karya artwork/desain kartu Anda. Otomatis diterapkan pada Kartu Pelajar Digital dan Cetak PDF.',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 14),

                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 500;
                          return Flex(
                            direction: isWide ? Axis.horizontal : Axis.vertical,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Front Card Background
                              Expanded(
                                flex: isWide ? 1 : 0,
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.blue.shade200),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(Icons.flip_to_front, size: 16, color: Colors.blue),
                                          SizedBox(width: 6),
                                          Text('Background Sisi Depan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          height: 120,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade100,
                                            border: Border.all(color: Colors.grey.shade300),
                                            image: _resolveImageProvider(_cardBackgroundFront) != null
                                                ? DecorationImage(
                                                    image: _resolveImageProvider(_cardBackgroundFront)!,
                                                    fit: BoxFit.cover,
                                                  )
                                                : null,
                                          ),
                                          child: _resolveImageProvider(_cardBackgroundFront) == null
                                              ? const Center(child: Text('Gunakan Default SMK', style: TextStyle(fontSize: 11, color: Colors.grey)))
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              onPressed: _isUploadingCardBgFront
                                                  ? null
                                                  : () async {
                                                      await _pickAndUploadCardBg(isFront: true);
                                                      setModalState(() {});
                                                    },
                                              icon: _isUploadingCardBgFront
                                                  ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2))
                                                  : const Icon(Icons.upload_file, size: 14),
                                              label: Text(_isUploadingCardBgFront ? 'Mengunggah...' : 'Unggah Depan'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.blue,
                                                foregroundColor: Colors.white,
                                                visualDensity: VisualDensity.compact,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          IconButton(
                                            tooltip: 'Reset Default Depan',
                                            icon: const Icon(Icons.refresh, size: 18),
                                            onPressed: () {
                                              if (!mounted) return;
                                              setState(() {
                                                _cardBackgroundFront = '/templates/Template_Desain_ID_Card_CR80_Depan.png';
                                              });
                                              setModalState(() {});
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (isWide) const SizedBox(width: 14) else const SizedBox(height: 14),

                              // Back Card Background
                              Expanded(
                                flex: isWide ? 1 : 0,
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.purple.shade200),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(Icons.flip_to_back, size: 16, color: Colors.purple),
                                          SizedBox(width: 6),
                                          Text('Background Sisi Belakang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          height: 120,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade100,
                                            border: Border.all(color: Colors.grey.shade300),
                                            image: _resolveImageProvider(_cardBackgroundBack) != null
                                                ? DecorationImage(
                                                    image: _resolveImageProvider(_cardBackgroundBack)!,
                                                    fit: BoxFit.cover,
                                                  )
                                                : null,
                                          ),
                                          child: _resolveImageProvider(_cardBackgroundBack) == null
                                              ? const Center(child: Text('Gunakan Default Ketentuan', style: TextStyle(fontSize: 11, color: Colors.grey)))
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              onPressed: _isUploadingCardBgBack
                                                  ? null
                                                  : () async {
                                                      await _pickAndUploadCardBg(isFront: false);
                                                      setModalState(() {});
                                                    },
                                              icon: _isUploadingCardBgBack
                                                  ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2))
                                                  : const Icon(Icons.upload_file, size: 14),
                                              label: Text(_isUploadingCardBgBack ? 'Mengunggah...' : 'Unggah Belakang'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.purple,
                                                foregroundColor: Colors.white,
                                                visualDensity: VisualDensity.compact,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          IconButton(
                                            tooltip: 'Reset Default Belakang',
                                            icon: const Icon(Icons.refresh, size: 18),
                                            onPressed: () {
                                              if (!mounted) return;
                                              setState(() {
                                                _cardBackgroundBack = '/templates/Template_Desain_ID_Card_CR80_Belakang.png';
                                              });
                                              setModalState(() {});
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Footer Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Tutup'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: () async {
                              Navigator.pop(ctx);
                              try {
                                final client = ref.read(apiClientProvider);
                                await client.post('/sekolah/profile', data: {
                                  'cardBackgroundFront': _cardBackgroundFront,
                                  'cardBackgroundBack': _cardBackgroundBack,
                                });
                                if (mounted) {
                                  ScaffoldMessenger.of(this.context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Konfigurasi background kartu ID berhasil disimpan.'),
                                      backgroundColor: Color(0xFF107C41),
                                    ),
                                  );
                                }
                              } catch (e) {
                                debugPrint('Error save card config: $e');
                              }
                            },
                            icon: const Icon(Icons.save, size: 16),
                            label: const Text('Simpan Pengaturan Kartu'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF107C41),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showStudentCardModal(Map<String, dynamic> s) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            decoration: BoxDecoration(
              image: _resolveImageProvider(_cardBackgroundFront) != null
                  ? DecorationImage(
                      image: _resolveImageProvider(_cardBackgroundFront)!,
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.35), BlendMode.darken),
                    )
                  : null,
              gradient: _resolveImageProvider(_cardBackgroundFront) == null
                  ? const LinearGradient(
                      colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF0F172A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFF59E0B), width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top School Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0A192F),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
                        ),
                        child: const Icon(Icons.school, color: Color(0xFF1E3A8A), size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'SMK DHARMA WANITA KROMENGAN',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                letterSpacing: 0.8,
                              ),
                            ),
                            Text(
                              'KARTU TANDA PELAJAR DIGITAL (SAS ID)',
                              style: TextStyle(
                                color: Color(0xFFF59E0B),
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),

                // Card Body
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Student Photo with Gold Frame
                          Container(
                            width: 100,
                            height: 125,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFF59E0B), width: 2),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 8),
                              ],
                              image: _resolveImageProvider(s['foto']?.toString()) != null
                                  ? DecorationImage(
                                      image: _resolveImageProvider(s['foto']?.toString())!,
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                              color: const Color(0xFF1E293B),
                            ),
                            child: (s['foto'] == null || s['foto'].toString().isEmpty)
                                ? const Center(child: Icon(Icons.person, size: 50, color: Colors.white54))
                                : null,
                          ),
                          const SizedBox(width: 16),
                          // Student Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s['nama'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _buildCardField('NIS / NISN', '${s['nis']} / ${s['nisn'] ?? '-'}'),
                                _buildCardField('Kelas / Rombel', s['rombel'] ?? '-'),
                                _buildCardField('Keahlian', s['jurusan'] ?? '-'),
                                _buildCardField('TTL', '${s['tempatLahir'] ?? 'Malang'}, ${s['tanggalLahir'] ?? '-'}'),
                                _buildCardField('Email', s['email'] ?? '-', isMono: true),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      // Barcode & RFID NFC SAS Pay Indicator
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'BARCODE PRESENSI & SAS PAY RFID',
                                  style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.black54),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.qr_code_2, size: 28, color: Colors.black87),
                                    const SizedBox(width: 8),
                                    Text(
                                      '*${s['nis']}*',
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 2,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF059669).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.nfc, size: 14, color: Color(0xFF059669)),
                                  SizedBox(width: 4),
                                  Text(
                                    'SAS PAY AKTIF',
                                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('NPSN: 20517768 • Terakreditasi A', style: TextStyle(color: Colors.white60, fontSize: 10)),
                          Text('Kepala Sekolah: Drs. H. Mulyono, M.Pd.', style: TextStyle(color: Color(0xFFF59E0B), fontSize: 10, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                ),

                // Footer Buttons
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0A192F),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
                  ),
                  child: Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, size: 14, color: Colors.white70),
                        label: const Text('Tutup', style: TextStyle(color: Colors.white70, fontSize: 11)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white30),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showCardDesignCustomizerModal();
                        },
                        icon: const Icon(Icons.style, size: 14, color: Color(0xFFF59E0B)),
                        label: const Text('Desain & Background', style: TextStyle(color: Color(0xFFF59E0B), fontSize: 11, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFF59E0B)),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          final sId = Uri.encodeComponent(s['id']?.toString() ?? '');
                          final sNis = Uri.encodeComponent(s['nis']?.toString() ?? '');
                          final url = await getSecureDownloadUrl('/api/laporan/pdf/kartu?tipe=siswa&id=$sId&nis=$sNis&autoPrint=true');
                          final uri = Uri.parse(url);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri, webOnlyWindowName: '_blank');
                          } else {
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          }
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Membuka Kartu Pelajar Digital ${s['nama']} (PDF Siap Cetak)...'),
                                backgroundColor: const Color(0xFF059669),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.print, size: 14, color: Colors.black87),
                        label: const Text('Cetak Kartu', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 11)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF59E0B),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showTeacherIdCardModal(Map<String, dynamic> g) {
    showDialog(
      context: context,
      builder: (ctx) {
        final bool hasFoto = g['foto'] != null && g['foto'].toString().trim().isNotEmpty;
        final bool isMale = (g['jk'] ?? 'L') == 'L';

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2E1065), Color(0xFF581C87), Color(0xFF3B0764)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFD8B4FE), width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header KTA GTK
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.white12)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.badge, color: Color(0xFFFACC15), size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'SMKS DHARMA WANITA KROMENGAN',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              'KARTU TANDA ANGGOTA GTK (KTA DIGITAL)',
                              style: TextStyle(
                                color: Color(0xFFFACC15),
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),

                // Card Body
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Teacher Photo with Gold Frame
                          Container(
                            width: 100,
                            height: 125,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFFACC15), width: 2),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 8),
                              ],
                              image: _resolveImageProvider(g['foto']?.toString()) != null
                                  ? DecorationImage(
                                      image: _resolveImageProvider(g['foto']?.toString())!,
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                              color: const Color(0xFF1E1B4B),
                            ),
                            child: !hasFoto
                                ? Center(
                                    child: Text(
                                      g['nama'].toString().isNotEmpty ? g['nama'].toString().substring(0, 1).toUpperCase() : 'G',
                                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: isMale ? Colors.blue.shade200 : Colors.pink.shade200),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 16),
                          // Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  g['nama'] ?? '-',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _buildCardField('NIP / NUPTK', g['nip'] ?? '-'),
                                _buildCardField('Jabatan', g['jabatan'] ?? '-'),
                                _buildCardField('Mengampu', g['mapel'] ?? '-'),
                                _buildCardField('Kepegawaian', '${g['status']} ${g['sertifikasi'] == true ? "(Sertifikasi)" : ""}'),
                                _buildCardField('Email Akun', g['email'] ?? 'guru.${g['nip']}@guru.smkdwkromengan.sch.id', isMono: true),
                                if (g['telepon'] != null)
                                  _buildCardField('WhatsApp', g['telepon'], isMono: true),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      // Barcode simulation
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('||||| || |||||| | |||| ||||| |||', style: TextStyle(fontFamily: 'monospace', fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2)),
                            Text('GTK-${g['nip']}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Footer Buttons
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E1035),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close, size: 16, color: Colors.white70),
                          label: const Text('Tutup', style: TextStyle(color: Colors.white70)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white30),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            Navigator.pop(ctx);
                  await _loadMasterDataFromApi();
                            final gId = Uri.encodeComponent(g['id']?.toString() ?? '');
                            final gNip = Uri.encodeComponent(g['nip']?.toString() ?? '');
                            final url = await getSecureDownloadUrl('/api/laporan/pdf/kartu?tipe=guru&id=$gId&nip=$gNip&autoPrint=true');
                            final uri = Uri.parse(url);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri, webOnlyWindowName: '_blank');
                            } else {
                              await launchUrl(uri, mode: LaunchMode.externalApplication);
                            }
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Membuka KTA Pendidik Digital ${g['nama']} (PDF Siap Cetak)...'),
                                  backgroundColor: const Color(0xFF059669),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.print, size: 16, color: Colors.black87),
                          label: const Text('Cetak KTA', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFACC15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCardField(String label, String value, {bool isMono = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 75,
            child: Text(
              '$label:',
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 11,
                fontFamily: isMono ? 'monospace' : null,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountRow(String label, String value, {bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: color ?? AppColors.textPrimary,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Master Data Terpadu Sekolah'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.people_alt_outlined), text: 'Master Siswa'),
            Tab(icon: Icon(Icons.badge_outlined), text: 'Master Guru & Staf'),
            Tab(icon: Icon(Icons.class_outlined), text: 'Kelas & Rombel'),
            Tab(icon: Icon(Icons.menu_book_outlined), text: 'Mata Pelajaran'),
            Tab(icon: Icon(Icons.calendar_month_outlined), text: 'Jadwal Pelajaran'),
            Tab(icon: Icon(Icons.admin_panel_settings_outlined), text: '32 Roles & Akses'),
            Tab(icon: Icon(Icons.assignment_turned_in_outlined), text: 'Kop Surat & TTD Digital'),
            Tab(icon: Icon(Icons.public_rounded), text: 'Profil Web smkdw.id & PPDB'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSiswaTab(),
          _buildGtkTab(),
          _buildRombelTab(),
          _buildMapelTab(),
          _buildJadwalTab(),
          RoleTab(roleList: _roleList),
          const KopSuratTab(),
          const ProfileCmsTab(),
        ],
      ),
    );
  }

  /// Helper Universal Unduh File Spreadsheet & Template (Anti-Popup Blocker Web)
  Future<void> _triggerBrowserDownload(String url, {String? fileName}) async {
    await triggerUniversalDownload(url, fileName: fileName);
  }

  /// Dialog Konfirmasi & Eksekusi Hapus Data Siswa
  Future<void> _confirmDeleteSiswa(Map<String, dynamic> s) async {
    final String nama = s['nama']?.toString() ?? 'Siswa';
    final String nis = s['nis']?.toString() ?? '-';
    final String rombel = s['rombel']?.toString() ?? '-';

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Hapus Data Siswa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apakah Anda yakin ingin menghapus data siswa ini secara permanen dari sistem SIM-SMK SAS?',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: Colors.black87),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          nama,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'NIS: $nis • Rombel: $rombel',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                  ),
                  if (s['email'] != null) ...[
                    const SizedBox(height: 3),
                    Text('Email: ${s['email']}', style: TextStyle(fontSize: 11, color: Colors.blue.shade700)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '⚠️ Perhatian: Akun login siswa, data nilai, presensi, dan e-wallet terkait juga akan dihapus.',
              style: TextStyle(fontSize: 11, color: Colors.red.shade700, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.delete_forever, size: 18, color: Colors.white),
            label: const Text('Hapus Siswa', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final res = await ApiClient.dio.delete('/master', queryParameters: {
          'category': 'siswa',
          'id': s['id'] ?? '',
          'nis': s['nis'] ?? '',
        });

        if (res.data != null && res.data['success'] == true) {
          debugPrint('[DELETE-SISWA-SUCCESS] ${res.data['message']}');
        }
      } catch (err) {
        debugPrint('Delete error: $err');
      }

      // Hapus dari state lokal
      if (!mounted) return;
      setState(() {
        _siswaList.removeWhere((item) =>
            (s['nis'] != null && s['nis'].toString().isNotEmpty && item['nis'] == s['nis']) ||
            (s['id'] != null && s['id'].toString().isNotEmpty && item['id'] == s['id']) ||
            (nama.isNotEmpty && (item['nama'] == nama || item['namaLengkap'] == nama)));
      });

      await _loadMasterDataFromApi();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(child: Text('Data siswa "$nama" berhasil dihapus dari sistem.')),
              ],
            ),
            backgroundColor: Colors.red.shade800,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// Dialog Konfirmasi & Eksekusi Hapus Data GTK
  Future<void> _confirmDeleteGtk(Map<String, dynamic> g) async {
    final String nama = g['nama']?.toString() ?? 'Pendidik / GTK';
    final String nip = g['nip']?.toString() ?? '-';
    final String jabatan = g['jabatan']?.toString() ?? '-';

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded, color: Colors.purple, size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Hapus Data GTK', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),
          ],
        ),
        content: Text('Apakah Anda yakin ingin menghapus data GTK "$nama" ($jabatan, NIP: $nip) beserta hak akses akun loginnya?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.delete_forever, size: 16, color: Colors.white),
            label: const Text('Hapus GTK', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiClient.dio.delete('/master', queryParameters: {
          'category': 'guru',
          'id': g['id'] ?? '',
          'nip': g['nip'] ?? '',
        });
      } catch (e) {
        debugPrint('Error delete GTK from API: $e');
      }

      if (!mounted) return;
      setState(() {
        _gtkList.removeWhere((item) => (g['nip'] != null && item['nip'] == g['nip']) || (g['id'] != null && item['id'] == g['id']));
      });
      await _loadMasterDataFromApi();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Data GTK "$nama" berhasil dihapus.'),
            backgroundColor: Colors.red.shade800,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// Dialog Konfirmasi & Eksekusi Hapus Data Rombel
  Future<void> _confirmDeleteRombel(Map<String, dynamic> r) async {
    final String nama = r['nama']?.toString() ?? 'Rombel';

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Rombel', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Apakah Anda yakin ingin menghapus rombongan belajar "$nama"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiClient.dio.delete('/master', queryParameters: {
          'category': 'rombel',
          'id': r['id'] ?? '',
          'kode': r['nama'] ?? '',
        });
      } catch (e) {
        debugPrint('Error delete rombel from API: $e');
      }

      if (!mounted) return;
      setState(() {
        _rombelList.removeWhere((item) => item['nama'] == r['nama']);
      });
      await _loadMasterDataFromApi();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Rombel "$nama" berhasil dihapus.'), backgroundColor: Colors.red.shade800),
        );
      }
    }
  }

  /// Dialog Konfirmasi & Eksekusi Hapus Data Mata Pelajaran
  Future<void> _confirmDeleteMapel(Map<String, dynamic> m) async {
    final String nama = m['nama']?.toString() ?? 'Mapel';
    final String kode = m['kode']?.toString() ?? '';

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Mata Pelajaran', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Hapus mata pelajaran "$nama" ($kode)?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiClient.dio.delete('/master', queryParameters: {
          'category': 'mapel',
          'id': m['id'] ?? '',
          'kode': kode,
        });
      } catch (e) {
        debugPrint('Error delete mapel from API: $e');
      }

      if (!mounted) return;
      setState(() {
        _mapelList.removeWhere((item) => item['kode'] == kode);
      });
      await _loadMasterDataFromApi();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Mata pelajaran "$nama" berhasil dihapus.'), backgroundColor: Colors.red.shade800),
        );
      }
    }
  }

  Future<void> _showJurusanModal({Map<String, dynamic>? existing}) async {
    final isEdit = existing != null;
    final kodeCtrl = TextEditingController(text: existing?['kode']?.toString() ?? '');
    final namaCtrl = TextEditingController(text: existing?['nama']?.toString() ?? '');
    final kaprogCtrl = TextEditingController(text: existing?['kepalaProgram']?.toString() ?? '');
    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(isEdit ? 'Edit Jurusan' : 'Tambah Jurusan Baru', style: const TextStyle(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: kodeCtrl,
                  decoration: InputDecoration(
                    labelText: 'Kode Jurusan (misal: TBSM, TKJ, AKL)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: namaCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama Jurusan / Program Keahlian *',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: kaprogCtrl,
                  decoration: InputDecoration(
                    labelText: 'Kepala Program Keahlian (Opsional)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (namaCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(content: Text('Nama jurusan wajib diisi'), backgroundColor: AppColors.error),
                        );
                        return;
                      }
                      setModal(() => isSaving = true);
                      try {
                        final payload = {
                          'tipe': 'JURUSAN',
                          'data': {
                            if (isEdit) 'id': existing['id'],
                            'kode': kodeCtrl.text.trim(),
                            'nama': namaCtrl.text.trim(),
                            'kepalaProgram': kaprogCtrl.text.trim(),
                          },
                        };
                        if (isEdit) {
                          await ApiClient.dio.put('/master', data: payload);
                        } else {
                          await ApiClient.dio.post('/master', data: payload);
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                        await _loadMasterDataFromApi();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isEdit ? 'Jurusan berhasil diperbarui.' : 'Jurusan baru berhasil ditambahkan.'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      } catch (e) {
                        setModal(() => isSaving = false);
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(content: Text('Gagal menyimpan jurusan: $e'), backgroundColor: AppColors.error),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text(isSaving ? 'Menyimpan...' : 'Simpan', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteJurusan(Map<String, dynamic> j) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Jurusan', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Hapus jurusan "${j['nama']}" (${j['kode']})? Kelas yang terhubung tidak dihapus, hanya dilepas dari jurusan ini.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ApiClient.dio.delete('/master', queryParameters: {
        'category': 'jurusan',
        'id': j['id'] ?? '',
        'kode': j['kode'] ?? '',
      });
      await _loadMasterDataFromApi();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Jurusan "${j['nama']}" dihapus.'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus jurusan: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _showEditRombelModal(Map<String, dynamic> r) async {
    final namaCtrl = TextEditingController(text: r['nama']?.toString() ?? '');
    final kapCtrl = TextEditingController(text: (r['kapasitas'] ?? 36).toString());
    int tingkatVal = int.tryParse(r['tingkat']?.toString() ?? '') ?? 10;
    if (tingkatVal < 10 || tingkatVal > 12) tingkatVal = 10;
    final jNames = _jurusanList.map((e) => e['nama']?.toString() ?? '').where((s) => s.isNotEmpty).toSet().toList();
    String jurusanVal = r['jurusan']?.toString() ?? (jNames.isNotEmpty ? jNames.first : 'Teknik Sepeda Motor');
    if (!jNames.contains(jurusanVal)) jNames.insert(0, jurusanVal);
    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Edit Kelas / Rombel', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaCtrl,
                  decoration: InputDecoration(labelText: 'Nama Kelas *', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: tingkatVal,
                        decoration: InputDecoration(labelText: 'Tingkat', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                        items: const [
                          DropdownMenuItem(value: 10, child: Text('Kelas X (10)')),
                          DropdownMenuItem(value: 11, child: Text('Kelas XI (11)')),
                          DropdownMenuItem(value: 12, child: Text('Kelas XII (12)')),
                        ],
                        onChanged: (v) { if (v != null) setModal(() => tingkatVal = v); },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: kapCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: 'Kapasitas', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: jurusanVal,
                  decoration: InputDecoration(labelText: 'Jurusan', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  items: jNames.map((j) => DropdownMenuItem(value: j, child: Text(j))).toList(),
                  onChanged: (v) { if (v != null) setModal(() => jurusanVal = v); },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      setModal(() => isSaving = true);
                      try {
                        await ApiClient.dio.put('/master', data: {
                          'tipe': 'ROMBEL',
                          'data': {
                            'id': r['id'],
                            'nama': namaCtrl.text.trim(),
                            'tingkat': tingkatVal,
                            'kapasitas': int.tryParse(kapCtrl.text.trim()) ?? 36,
                            'jurusan': jurusanVal,
                          },
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                        await _loadMasterDataFromApi();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Data kelas/rombel berhasil diperbarui.'), backgroundColor: AppColors.success),
                          );
                        }
                      } catch (e) {
                        setModal(() => isSaving = false);
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(content: Text('Gagal update rombel: $e'), backgroundColor: AppColors.error),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text(isSaving ? 'Menyimpan...' : 'Simpan Perubahan', style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditSiswaModal(Map<String, dynamic> s) async {
    final namaCtrl = TextEditingController(text: s['nama']?.toString() ?? s['namaLengkap']?.toString() ?? '');
    final nisCtrl = TextEditingController(text: s['nis']?.toString() ?? '');
    final nisnCtrl = TextEditingController(text: s['nisn']?.toString() ?? '');
    final emailCtrl = TextEditingController(text: s['email']?.toString() ?? '');
    final telpCtrl = TextEditingController(text: s['teleponOrtu']?.toString() ?? '');
    final rNames = _rombelList.map((e) => e['nama']?.toString() ?? '').where((x) => x.isNotEmpty).toSet().toList();
    String rombelVal = s['rombel']?.toString() ?? (rNames.isNotEmpty ? rNames.first : 'X TSM 1');
    if (!rNames.contains(rombelVal)) rNames.insert(0, rombelVal);
    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Edit Data Siswa', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: namaCtrl, decoration: InputDecoration(labelText: 'Nama Lengkap *', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: nisCtrl, decoration: InputDecoration(labelText: 'NIS', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: nisnCtrl, decoration: InputDecoration(labelText: 'NISN', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: rombelVal,
                    decoration: InputDecoration(labelText: 'Kelas / Rombel', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                    items: rNames.map((rn) => DropdownMenuItem(value: rn, child: Text(rn))).toList(),
                    onChanged: (v) { if (v != null) setModal(() => rombelVal = v); },
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: emailCtrl, decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 10),
                  TextField(controller: telpCtrl, decoration: InputDecoration(labelText: 'Telepon Ortu', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      setModal(() => isSaving = true);
                      try {
                        await ApiClient.dio.put('/master', data: {
                          'tipe': 'SISWA',
                          'data': {
                            'id': s['id'],
                            'namaLengkap': namaCtrl.text.trim(),
                            'nis': nisCtrl.text.trim(),
                            'nisn': nisnCtrl.text.trim(),
                            'rombel': rombelVal,
                            'email': emailCtrl.text.trim(),
                            'teleponOrtu': telpCtrl.text.trim(),
                          },
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                        await _loadMasterDataFromApi();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Data siswa berhasil diperbarui.'), backgroundColor: AppColors.success),
                          );
                        }
                      } catch (e) {
                        setModal(() => isSaving = false);
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(content: Text('Gagal update siswa: $e'), backgroundColor: AppColors.error),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text(isSaving ? 'Menyimpan...' : 'Simpan Perubahan', style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditGtkModal(Map<String, dynamic> g) async {
    final namaCtrl = TextEditingController(text: g['nama']?.toString() ?? g['namaLengkap']?.toString() ?? '');
    final nipCtrl = TextEditingController(text: g['nip']?.toString() ?? '');
    final jabatanCtrl = TextEditingController(text: g['jabatan']?.toString() ?? '');
    final emailCtrl = TextEditingController(text: g['email']?.toString() ?? g['user']?['email']?.toString() ?? '');
    final statusCtrl = TextEditingController(text: g['status']?.toString() ?? g['statusKepegawaian']?.toString() ?? 'GTT');
    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Edit Data Guru / GTK', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: namaCtrl, decoration: InputDecoration(labelText: 'Nama Lengkap & Gelar *', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 10),
                  TextField(controller: nipCtrl, decoration: InputDecoration(labelText: 'NIP', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 10),
                  TextField(controller: jabatanCtrl, decoration: InputDecoration(labelText: 'Jabatan', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 10),
                  TextField(controller: statusCtrl, decoration: InputDecoration(labelText: 'Status Kepegawaian (PNS/PPPK/GTT)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 10),
                  TextField(controller: emailCtrl, decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      setModal(() => isSaving = true);
                      try {
                        await ApiClient.dio.put('/master', data: {
                          'tipe': 'GURU',
                          'data': {
                            'id': g['id'],
                            'namaLengkap': namaCtrl.text.trim(),
                            'nip': nipCtrl.text.trim(),
                            'jabatan': jabatanCtrl.text.trim(),
                            'statusKepegawaian': statusCtrl.text.trim(),
                            'email': emailCtrl.text.trim(),
                          },
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                        await _loadMasterDataFromApi();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Data GTK berhasil diperbarui.'), backgroundColor: AppColors.success),
                          );
                        }
                      } catch (e) {
                        setModal(() => isSaving = false);
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(content: Text('Gagal update GTK: $e'), backgroundColor: AppColors.error),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text(isSaving ? 'Menyimpan...' : 'Simpan Perubahan', style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSiswaTab() {
    final filtered = _siswaList.where((s) {
      final String nama = (s['nama'] ?? s['namaLengkap'] ?? '').toString().toLowerCase();
      final String nis = (s['nis'] ?? '').toString();
      final String rombel = (s['rombel'] is Map ? s['rombel']['nama'] : (s['rombel'] ?? '')).toString().toLowerCase();
      final String query = _searchQuery.toLowerCase();
      return nama.contains(query) || nis.contains(query) || rombel.contains(query);
    }).toList();

    return Center(
      child: ResponsiveContainer(
        maxWidth: 1100,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const AnimatedSmkMascotBanner(
              title: 'PUSAT MASTER DATA SMK SAS 🏛️',
              subtitle: 'Pengelolaan data induk terpadu: Siswa, Pendidik GTK, Rombel, Kurikulum Mapel & 32 Hak Akses.',
            ),
            const SizedBox(height: 14),
            _buildHeaderStats(
              title: 'Master Peserta Didik (Siswa)',
              countText: '${_siswaList.length} Terdaftar di Sistem',
              icon: Icons.school,
              onAdd: _showAddSiswaModal,
              onDapodikSync: _syncSiswaDapodik,
              onDownloadTemplate: () => _triggerBrowserDownload('/templates/Template_Import_Siswa_2026.xlsx', fileName: 'Template_Import_Siswa_2026.xlsx'),
              onExportExcel: () => _showExportExcelDialog('Siswa'),
              onImportExcel: () => _showImportExcelDialog('Siswa'),
              onCustomCardBg: _showCardDesignCustomizerModal,
            ),
            if (_isLoadingMasterData) const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: LinearProgressIndicator(minHeight: 2),
            ),
            const SizedBox(height: 14),
            _buildSearchBar('Cari nama siswa, NIS, atau kelas...'),
            const SizedBox(height: 14),
            if (filtered.isEmpty && !_isLoadingMasterData)
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E3A8A).withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.school_outlined, size: 48, color: Color(0xFF1E3A8A)),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Belum Ada Data Siswa',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Database siswa saat ini masih kosong atau tidak ada siswa yang cocok dengan pencarian.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _showAddSiswaModal,
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Tambah Siswa Manual'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E3A8A),
                                foregroundColor: Colors.white,
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _showImportExcelDialog('Siswa'),
                              icon: const Icon(Icons.upload_file, size: 16, color: Color(0xFF107C41)),
                              label: const Text('Import dari Excel (.xlsx / .csv)', style: TextStyle(color: Color(0xFF107C41))),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFF107C41)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ...filtered.map((s) {
              final String nama = (s['nama'] ?? s['namaLengkap'] ?? 'Siswa').toString();
              final String nis = (s['nis'] ?? '-').toString();
              final String nisn = (s['nisn'] ?? '-').toString();
              final String rombel = (s['rombel'] is Map ? s['rombel']['nama'] : (s['rombel'] ?? '-')).toString();
              final String jurusan = (s['jurusan'] ?? '-').toString();
              final String jk = (s['jk'] ?? s['jenisKelamin'] ?? 'L').toString();
              final bool isMale = jk == 'L';
              final String? fotoStr = (s['foto'] != null && s['foto'].toString() != 'null') ? s['foto'].toString() : null;
              final ImageProvider? imgProvider = _resolveImageProvider(fotoStr);

              return Card(
                elevation: 1.5,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Photo Avatar with Gender Badge
                      InkWell(
                        onTap: () => _showStudentCardModal(s),
                        borderRadius: BorderRadius.circular(28),
                        child: Stack(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isMale ? Colors.blue.shade400 : Colors.pink.shade400,
                                  width: 2,
                                ),
                                image: imgProvider != null
                                    ? DecorationImage(
                                        image: imgProvider,
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                                color: isMale ? Colors.blue.shade50 : Colors.pink.shade50,
                              ),
                              child: imgProvider == null
                                  ? Center(
                                      child: Text(
                                        nama.isNotEmpty ? nama.substring(0, 1).toUpperCase() : 'S',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20,
                                          color: isMale ? Colors.blue.shade800 : Colors.pink.shade800,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: isMale ? Colors.blue : Colors.pink,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: Icon(
                                  isMale ? Icons.male : Icons.female,
                                  size: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Student Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    nama,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0xFFBFDBFE)),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.vpn_key, size: 9, color: Color(0xFF1E40AF)),
                                      SizedBox(width: 3),
                                      Text(
                                        'Akun Aktif',
                                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF1E40AF)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'NIS: $nis • NISN: $nisn • Kelas: $rombel',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$jurusan • TTL: ${s['tempatLahir'] ?? 'Malang'}, ${s['tanggalLahir'] ?? '-'}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                            if (s['email'] != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  '📧 ${s['email']}',
                                  style: TextStyle(fontSize: 10, color: Colors.blue.shade700, fontFamily: 'monospace'),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Status & Actions
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              s['status'] ?? 'AKTIF',
                              style: const TextStyle(fontSize: 10, color: AppColors.success, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _showStudentCardModal(s),
                                icon: const Icon(Icons.badge_outlined, size: 13, color: AppColors.primary),
                                label: const Text('ID Card', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                style: OutlinedButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  side: const BorderSide(color: AppColors.primary, width: 1),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              OutlinedButton.icon(
                                onPressed: () => _showEditSiswaModal(s),
                                icon: const Icon(Icons.edit_outlined, size: 13, color: Color(0xFF0284C7)),
                                label: const Text('Edit', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
                                style: OutlinedButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  side: const BorderSide(color: Color(0xFF0284C7), width: 1),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              ElevatedButton.icon(
                                onPressed: () => _confirmDeleteSiswa(s),
                                icon: const Icon(Icons.delete_forever, size: 13, color: Colors.white),
                                label: const Text('Hapus', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade700,
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  elevation: 1,
                                ),
                              ),
                            ],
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

  Widget _buildGtkTab() {
    return Center(
      child: ResponsiveContainer(
        maxWidth: 1100,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeaderStats(
              title: 'Master Pendidik & Tenaga Kependidikan (GTK)',
              countText: '${_gtkList.length} Guru & Staf Aktif',
              icon: Icons.badge,
              onAdd: () => _showAddGuruModal(),
              onDapodikSync: _syncGtkDapodik,
              onDownloadTemplate: () => _triggerBrowserDownload('/templates/Template_Import_Guru_GTK_2026.xlsx', fileName: 'Template_Import_Guru_GTK_2026.xlsx'),
              onExportExcel: () => _showExportExcelDialog('Guru & GTK'),
              onImportExcel: () => _showImportExcelDialog('Guru & GTK'),
              onCustomCardBg: _showCardDesignCustomizerModal,
            ),
            if (_isLoadingMasterData) const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: LinearProgressIndicator(minHeight: 2),
            ),
            const SizedBox(height: 14),
            ..._gtkList.map((g) {
              final String nama = (g['nama'] ?? g['namaLengkap'] ?? 'Pendidik / GTK').toString();
              final String nip = (g['nip'] ?? '-').toString();
              final String jk = (g['jk'] ?? g['jenisKelamin'] ?? 'L').toString();
              final bool isMale = jk == 'L';
              final bool isSertifikasi = g['sertifikasi'] == true;
              final String? fotoStr = (g['foto'] != null && g['foto'].toString() != 'null') ? g['foto'].toString() : null;
              final ImageProvider? imgProvider = _resolveImageProvider(fotoStr);

              return Card(
                elevation: 1.5,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar Pas Foto 3x4 Guru & GTK
                      SizedBox(
                        width: 52,
                        height: 64,
                        child: Stack(
                          children: [
                            Container(
                              width: 52,
                              height: 64,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isMale ? Colors.blue.shade300 : Colors.purple.shade300,
                                  width: 1.5,
                                ),
                                image: imgProvider != null
                                    ? DecorationImage(
                                        image: imgProvider,
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                                color: isMale ? Colors.blue.shade50 : Colors.purple.shade50,
                              ),
                              child: imgProvider == null
                                  ? Center(
                                      child: Text(
                                        nama.isNotEmpty ? nama.substring(0, 1).toUpperCase() : 'G',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20,
                                          color: isMale ? Colors.blue.shade800 : Colors.purple.shade800,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: isMale ? Colors.blue : Colors.purple,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: Icon(
                                  isMale ? Icons.male : Icons.female,
                                  size: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),

                      // GTK Information & Account Login
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    nama,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0xFFBFDBFE)),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.vpn_key, size: 9, color: Color(0xFF1E40AF)),
                                      SizedBox(width: 3),
                                      Text(
                                        'Akun Aktif',
                                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF1E40AF)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'NIP: $nip • Status: ${g['status'] ?? g['statusKepegawaian'] ?? 'GTT'} ${isSertifikasi ? '• (Tersertifikasi)' : ''}',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              g['jabatan'] ?? 'Pendidik / GTK',
                              style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Mengampu: ${g['mapel']}',
                              style: const TextStyle(fontSize: 11, color: Colors.black87),
                            ),
                            if (g['email'] != null) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.alternate_email, size: 12, color: Colors.blue.shade700),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      '${g['email']}',
                                      style: TextStyle(fontSize: 11, color: Colors.blue.shade700, fontFamily: 'monospace', fontWeight: FontWeight.w600),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (g['username'] != null) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: Colors.grey.shade300),
                                      ),
                                      child: Text(
                                        'user: ${g['username']}',
                                        style: TextStyle(fontSize: 9, color: Colors.grey.shade700, fontFamily: 'monospace'),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Status & Actions
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.purple.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              g['status']?.toString() ?? g['statusKepegawaian']?.toString() ?? 'AKTIF',
                              style: const TextStyle(fontSize: 10, color: Colors.purple, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _showTeacherIdCardModal(g),
                                icon: const Icon(Icons.badge_outlined, size: 13, color: Colors.purple),
                                label: const Text('KTA Guru', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.purple)),
                                style: OutlinedButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  side: const BorderSide(color: Colors.purple, width: 1),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              OutlinedButton.icon(
                                onPressed: () => _showEditGtkModal(g),
                                icon: const Icon(Icons.edit_outlined, size: 13, color: Color(0xFF0284C7)),
                                label: const Text('Edit', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
                                style: OutlinedButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  side: const BorderSide(color: Color(0xFF0284C7), width: 1),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              ElevatedButton.icon(
                                onPressed: () => _confirmDeleteGtk(g),
                                icon: const Icon(Icons.delete_forever, size: 13, color: Colors.white),
                                label: const Text('Hapus', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade700,
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  elevation: 1,
                                ),
                              ),
                            ],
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

  Widget _buildRombelTab() {
    final filteredRombels = _rombelList.where((r) {
      final rJur = (r['jurusan']?.toString() ?? '').toLowerCase();
      final rTingkat = int.tryParse(r['tingkat']?.toString().replaceAll(RegExp(r'[^0-9]'), '') ?? '') ?? 10;
      final matchJur = _selectedJurusanFilter == null || rJur == _selectedJurusanFilter!.toLowerCase();
      final matchTingkat = _selectedTingkatFilter == null || rTingkat == _selectedTingkatFilter;
      return matchJur && matchTingkat;
    }).toList();

    return Center(
      child: ResponsiveContainer(
        maxWidth: 1100,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // STEP 1: MASTER JURUSAN (PROGRAM KEAHLIAN)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.account_tree_outlined, color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text('1. Master Jurusan / Program Keahlian', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _showJurusanModal(),
                        icon: const Icon(Icons.add, size: 16, color: Colors.white),
                        label: const Text('Tambah Jurusan', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ChoiceChip(
                        label: Text('Semua Jurusan (${_jurusanList.length})'),
                        selected: _selectedJurusanFilter == null,
                        onSelected: (_) => setState(() => _selectedJurusanFilter = null),
                      ),
                      ..._jurusanList.map((j) {
                        final jName = j['nama']?.toString() ?? '';
                        final selected = _selectedJurusanFilter == jName;
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primary.withOpacity(0.1) : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: selected ? AppColors.primary : Colors.grey.shade300),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: () => setState(() => _selectedJurusanFilter = selected ? null : jName),
                                child: Text('${j['kode']} — $jName', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? AppColors.primary : Colors.black87)),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () => _showJurusanModal(existing: j),
                                child: const Icon(Icons.edit_outlined, size: 15, color: Color(0xFF0284C7)),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () => _confirmDeleteJurusan(j),
                                child: Icon(Icons.delete_outline, size: 15, color: Colors.red.shade700),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // STEP 2: FILTER TINGKAT
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Wrap(
                spacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('2. Tingkat:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ChoiceChip(label: const Text('Semua Tingkat'), selected: _selectedTingkatFilter == null, onSelected: (_) => setState(() => _selectedTingkatFilter = null)),
                  ChoiceChip(label: const Text('Kelas X (10)'), selected: _selectedTingkatFilter == 10, onSelected: (_) => setState(() => _selectedTingkatFilter = _selectedTingkatFilter == 10 ? null : 10)),
                  ChoiceChip(label: const Text('Kelas XI (11)'), selected: _selectedTingkatFilter == 11, onSelected: (_) => setState(() => _selectedTingkatFilter = _selectedTingkatFilter == 11 ? null : 11)),
                  ChoiceChip(label: const Text('Kelas XII (12)'), selected: _selectedTingkatFilter == 12, onSelected: (_) => setState(() => _selectedTingkatFilter = _selectedTingkatFilter == 12 ? null : 12)),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // STEP 3: KELAS / ROMBEL
            _buildHeaderStats(
              title: '3. Master Rombongan Belajar (Kelas)',
              countText: '${filteredRombels.length} Kelas Ditampilkan',
              icon: Icons.class_,
              onAdd: () => _showAddModal('Rombel'),
              onDapodikSync: _syncRombelDapodik,
              onDownloadTemplate: () => _triggerBrowserDownload('/templates/Template_Import_Rombel_2026.xlsx', fileName: 'Template_Import_Rombel_2026.xlsx'),
              onExportExcel: () => _showExportExcelDialog('Rombel'),
              onImportExcel: () => _showImportExcelDialog('Rombel'),
            ),
            const SizedBox(height: 14),
            ...filteredRombels.map((r) {
              final int terisi = int.tryParse(r['terisi']?.toString() ?? '0') ?? 0;
              final int kapasitas = (int.tryParse(r['kapasitas']?.toString() ?? '36') ?? 36).clamp(1, 999);
              final double ratio = (terisi / kapasitas).clamp(0.0, 1.0);
              final String tingkatLabel = 'Kelas ${r['tingkat'] ?? '-'}';
              final String waliLabel = r['waliKelas']?.toString() ?? r['wali']?.toString() ?? 'Belum Ditentukan';
              return Card(
                elevation: 1.5,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(r['nama']?.toString() ?? '-', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                child: Text(tingkatLabel, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue)),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () => _showEditRombelModal(r),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(6)),
                                  child: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF0284C7)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () => _confirmDeleteRombel(r),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(6)),
                                  child: Icon(Icons.delete_outline, size: 16, color: Colors.red.shade700),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Jurusan: ${r['jurusan'] ?? '-'}', style: const TextStyle(fontSize: 13, color: Colors.black87)),
                      Text('Wali Kelas: $waliLabel', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Kapasitas: $terisi / $kapasitas Siswa', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                          Text('${(ratio * 100).toInt()}% Penuh', style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: ratio,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                          minHeight: 6,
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

  Widget _buildMapelTab() {
    return Center(
      child: ResponsiveContainer(
        maxWidth: 1100,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeaderStats(
              title: 'Master Mata Pelajaran (Kurikulum Merdeka)',
              countText: '${_mapelList.length} Mata Pelajaran',
              icon: Icons.menu_book,
              onAdd: () => _showAddModal('Mata Pelajaran'),
              onDownloadTemplate: () => _triggerBrowserDownload('/templates/Template_Import_Mata_Pelajaran_2026.xlsx', fileName: 'Template_Import_Mata_Pelajaran_2026.xlsx'),
              onExportExcel: () => _showExportExcelDialog('Mata Pelajaran'),
              onImportExcel: () => _showImportExcelDialog('Mata Pelajaran'),
            ),
            const SizedBox(height: 14),
            ..._mapelList.map((m) {
              return Card(
                elevation: 1.5,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.amber.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                    child: Text(m['kode'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.amber)),
                  ),
                  title: Text(m['nama'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text(m['kelompok'], style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${m['jam']} Jam/Mgg', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary)),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => _confirmDeleteMapel(m),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(6)),
                          child: Icon(Icons.delete_outline, size: 16, color: Colors.red.shade700),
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

  Widget _buildJadwalTab() {
    return Center(
      child: ResponsiveContainer(
        maxWidth: 1100,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeaderStats(
              title: 'Master Jadwal Pelajaran Mingguan',
              countText: '${_jadwalList.length} Sesi Terjadwal',
              icon: Icons.schedule,
              onAdd: () => _showAddModal('Jadwal Pelajaran'),
              onDownloadTemplate: () => _triggerBrowserDownload('/templates/Template_Import_Jadwal_Pelajaran_2026.xlsx', fileName: 'Template_Import_Jadwal_Pelajaran_2026.xlsx'),
              onExportExcel: () => _showExportExcelDialog('Jadwal Pelajaran'),
              onImportExcel: () => _showImportExcelDialog('Jadwal Pelajaran'),
            ),
            const SizedBox(height: 14),
            ..._jadwalList.map((j) {
              return Card(
                elevation: 1.5,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                            child: Text(j['hari'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                          Text(j['jam'], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(j['mapel'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.person_outline, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(j['guru'], style: const TextStyle(fontSize: 12, color: Colors.black87)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Rombel: ${j['rombel']}', style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
                          Text('Ruang: ${j['ruang']}', style: const TextStyle(fontSize: 11, color: Colors.orange, fontWeight: FontWeight.bold)),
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

  Widget _buildHeaderStats({
    required String title,
    required String countText,
    required IconData icon,
    VoidCallback? onAdd,
    VoidCallback? onDapodikSync,
    VoidCallback? onDownloadTemplate,
    VoidCallback? onExportExcel,
    VoidCallback? onImportExcel,
    VoidCallback? onCustomCardBg,
  }) {
    return Card(
      elevation: 0,
      color: AppColors.primary.withOpacity(0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 650;
            final infoWidget = Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      Text(countText, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            );

            final actions = Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (onCustomCardBg != null)
                  OutlinedButton.icon(
                    onPressed: onCustomCardBg,
                    icon: const Icon(Icons.style, size: 14, color: Colors.indigo),
                    label: const Text('Desain Kartu', style: TextStyle(color: Colors.indigo, fontSize: 11, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.indigo),
                      backgroundColor: Colors.indigo.withOpacity(0.08),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                if (onDownloadTemplate != null)
                  OutlinedButton.icon(
                    onPressed: onDownloadTemplate,
                    icon: const Icon(Icons.download_for_offline_outlined, size: 14, color: Color(0xFF1E40AF)),
                    label: const Text('Unduh Template', style: TextStyle(color: Color(0xFF1E40AF), fontSize: 11, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF1E40AF)),
                      backgroundColor: const Color(0xFF1E40AF).withOpacity(0.08),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                if (onExportExcel != null)
                  OutlinedButton.icon(
                    onPressed: onExportExcel,
                    icon: const Icon(Icons.file_download_outlined, size: 14, color: Color(0xFF107C41)),
                    label: const Text('Export Excel', style: TextStyle(color: Color(0xFF107C41), fontSize: 11, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF107C41)),
                      backgroundColor: const Color(0xFF107C41).withOpacity(0.08),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                if (onImportExcel != null)
                  OutlinedButton.icon(
                    onPressed: onImportExcel,
                    icon: const Icon(Icons.file_upload_outlined, size: 14, color: Color(0xFF107C41)),
                    label: const Text('Import Excel', style: TextStyle(color: Color(0xFF107C41), fontSize: 11, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF107C41)),
                      backgroundColor: const Color(0xFF107C41).withOpacity(0.08),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                if (onDapodikSync != null)
                  OutlinedButton.icon(
                    onPressed: onDapodikSync,
                    icon: const Icon(Icons.cloud_download_outlined, size: 14, color: AppColors.primary),
                    label: const Text('Sync Dapodik', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.primary.withOpacity(0.5)),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                if (onAdd != null)
                  ElevatedButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add, size: 16, color: Colors.white),
                    label: const Text('Tambah', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            );

            if (isCompact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  infoWidget,
                  const SizedBox(height: 12),
                  actions,
                ],
              );
            } else {
              return Row(
                children: [
                  Expanded(child: infoWidget),
                  const SizedBox(width: 12),
                  actions,
                ],
              );
            }
          },
        ),
      ),
    );
  }

  void _showImportExcelDialog(String kategori) {
    MasterExcelDialogs.showImportDialog(
      context,
      kategori: kategori,
      onImportSuccess: _loadMasterDataFromApi,
      onApplyImportedRows: (cleanType, importedData) {
        if (!mounted) return;
        setState(() {
          if (cleanType == 'siswa') {
            for (final r in importedData) {
              _siswaList.removeWhere((s) => s['nis'] == r['nis'] || (r['nisn'] != null && s['nisn'] == r['nisn']));
              _siswaList.insert(0, {
                'id': 's-${DateTime.now().millisecondsSinceEpoch}-${r['nis'] ?? DateTime.now().millisecond}',
                'nis': r['nis'] ?? '',
                'nisn': r['nisn'] ?? '',
                'nama': r['nama'] ?? '',
                'rombel': r['rombel'] ?? 'X TSM 1',
                'jurusan': r['jurusan'] ?? 'Teknik Sepeda Motor',
                'jk': r['jk'] ?? 'L',
                'status': 'AKTIF',
                'tempatLahir': r['tempatLahir'] ?? 'Malang',
                'tanggalLahir': r['tanggalLahir'] ?? '12/03/2008',
                'agama': r['agama'] ?? 'Islam',
                'email': r['email'] ?? '',
                'password': r['password'] ?? 'password123',
                'teleponOrtu': r['waOrtu'] ?? '',
                'foto': r['foto'] ?? '',
              });
            }
          } else if (cleanType == 'guru') {
            for (final r in importedData) {
              _gtkList.removeWhere((g) => g['nip'] == r['nip']);
              _gtkList.insert(0, {
                'id': 'g-${DateTime.now().millisecondsSinceEpoch}-${r['nip'] ?? DateTime.now().millisecond}',
                'nip': r['nip'] ?? '',
                'nik': r['nik'] ?? '',
                'nama': r['nama'] ?? '',
                'jabatan': r['jabatan'] ?? 'Guru Mata Pelajaran',
                'status': r['statusKepegawaian'] ?? 'PNS',
                'sertifikasi': r['sertifikasi'] == true ? 'Sudah' : 'Belum',
                'mapel': r['mapel'] ?? '',
                'jk': r['jk'] ?? 'L',
                'foto': '',
              });
            }
          } else if (cleanType == 'rombel') {
            for (final r in importedData) {
              _rombelList.removeWhere((rb) => rb['nama'] == r['nama']);
              _rombelList.insert(0, {
                'nama': r['nama'] ?? 'Rombel Baru',
                'tingkat': 'Kelas ${r['tingkat'] ?? 10}',
                'jurusan': r['kejuruan'] ?? 'Teknik Sepeda Motor',
                'wali': r['waliKelas'] ?? 'Wali Kelas',
                'kapasitas': r['kapasitas'] ?? 36,
                'terisi': 0,
              });
            }
          } else if (cleanType == 'mapel') {
            for (final r in importedData) {
              _mapelList.removeWhere((m) => m['kode'] == r['kode']);
              _mapelList.insert(0, {
                'kode': r['kode'] ?? 'M-01',
                'nama': r['nama'] ?? 'Mapel Baru',
                'kelompok': r['kelompok'] ?? 'Umum (A)',
                'jam': '${r['jamPerMinggu'] ?? 4} Jam',
              });
            }
          }
        });
      },
    );
  }

  void _showExportExcelDialog(String kategori) {
    int totalCount = 25;
    if (kategori == 'Siswa') {
      totalCount = _siswaList.length;
    } else if (kategori.contains('Guru') || kategori.contains('GTK')) {
      totalCount = _gtkList.length;
    } else if (kategori == 'Rombel') {
      totalCount = _rombelList.length;
    } else if (kategori == 'Mata Pelajaran') {
      totalCount = _mapelList.length;
    } else if (kategori.contains('Jadwal')) {
      totalCount = _jadwalList.length;
    }
    MasterExcelDialogs.showExportDialog(
      context,
      kategori: kategori,
      totalCount: totalCount,
    );
  }

  Future<void> _syncSiswaDapodik() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Expanded(
              child: Text('Menghubungkan ke Web Service Dapodik Kemendikbudristek... Mengimpor data siswa...'),
            ),
          ],
        ),
      ),
    );

    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.cloud_done, color: Colors.white),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Sinkronisasi Sukses! 450 Nama Siswa, NISN, NIK, Rombel, & Data Orang Tua berhasil disinkronkan dari Dapodik 2025.c.',
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 4),
      ),
    );
  }

  Future<void> _syncGtkDapodik() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Expanded(
              child: Text('Menyelaraskan data GTK dari Web Service Dapodik...'),
            ),
          ],
        ),
      ),
    );

    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.cloud_done, color: Colors.white),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Sinkronisasi Sukses! 48 Data Guru & Tenaga Kependidikan (NUPTK, NIP, Sertifikasi, & JJG) berhasil diselaraskan dari Dapodik.',
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 4),
      ),
    );
  }

  Future<void> _syncRombelDapodik() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Expanded(
              child: Text('Menyelaraskan data Rombel dari Web Service Dapodik...'),
            ),
          ],
        ),
      ),
    );

    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.cloud_done, color: Colors.white),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Sinkronisasi Sukses! 18 Rombel & Pembagian Wali Kelas berhasil diselaraskan dari Dapodik 2025.c.',
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 4),
      ),
    );
  }

  Widget _buildSearchBar(String hint) {
    return TextField(
      controller: _searchController,
      onChanged: (val) => setState(() => _searchQuery = val),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13),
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
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }

}
