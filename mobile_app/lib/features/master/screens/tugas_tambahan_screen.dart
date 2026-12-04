import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/utils/universal_file_picker.dart';

class TugasTambahanScreen extends ConsumerStatefulWidget {
  final String? initialRole;

  const TugasTambahanScreen({super.key, this.initialRole});

  @override
  ConsumerState<TugasTambahanScreen> createState() => _TugasTambahanScreenState();
}

class _TugasTambahanScreenState extends ConsumerState<TugasTambahanScreen> {
  bool _isLoading = true;
  String _selectedRole = 'SEMUA';
  String _filterMode = 'SEMUA'; // 'SEMUA', 'BUTUH_VALIDASI', 'AKTIF', 'DISETUJUI'
  bool _showKpiSummary = false;
  Map<String, dynamic>? _summary;
  List<dynamic> _tasks = [];
  List<dynamic> _gtkList = [];
  String? _errorMessage;

  final List<Map<String, dynamic>> _roleTabs = [
    {'key': 'SEMUA', 'label': 'Semua Bidang', 'icon': Icons.dashboard_outlined},
    {'key': 'WAKA_KURIKULUM', 'label': 'Waka Kurikulum', 'icon': Icons.menu_book_outlined},
    {'key': 'WAKA_KESISWAAN', 'label': 'Waka Kesiswaan', 'icon': Icons.emoji_events_outlined},
    {'key': 'WAKA_SARPRAS', 'label': 'Waka Sarpras', 'icon': Icons.build_outlined},
    {'key': 'WAKA_HUMAS', 'label': 'Waka Humas', 'icon': Icons.handshake_outlined},
    {'key': 'KAPRODI', 'label': 'Kaprodi Kejuruan', 'icon': Icons.precision_manufacturing_outlined},
    {'key': 'WALI_KELAS', 'label': 'Wali Kelas', 'icon': Icons.supervisor_account_outlined},
    {'key': 'GURU', 'label': 'Guru Mapel', 'icon': Icons.school_outlined},
    {'key': 'GURU_BK', 'label': 'Guru BK', 'icon': Icons.psychology_outlined},
    {'key': 'KEPALA_LAB', 'label': 'Lab & Bengkel', 'icon': Icons.computer_outlined},
    {'key': 'KTU', 'label': 'Tata Usaha / KTU', 'icon': Icons.badge_outlined},
  ];

  // 43 Katalog Jobdesk Standar SMK SAS untuk Quick-Assign 1-Klik
  final List<Map<String, dynamic>> _standardCatalog = [
    // Kurikulum
    {
      'role': 'WAKA_KURIKULUM',
      'judul': 'Penyusunan KOSP & Kurikulum Operasional Satuan Pendidikan',
      'kategori': 'SUPERVISI',
      'deskripsi': 'Merumuskan struktur kurikulum merdeka, capaian pembelajaran (CP), dan tujuan pembelajaran kejuruan bersama tim pengembang kurikulum sekolah.',
      'output': 'Buku Dokumen KOSP Resmi Disahkan Pengawas & Kepala Sekolah',
      'bobot': 15.0,
    },
    {
      'role': 'WAKA_KURIKULUM',
      'judul': 'Supervisi Perangkat Ajar & Modul Ajar Seluruh Guru Mapel',
      'kategori': 'SUPERVISI',
      'deskripsi': 'Memeriksa kelengkapan ATP, Modul Ajar, Asesmen Diagnostik, dan KKTP seluruh guru mata pelajaran umum dan produktif kejuruan.',
      'output': '36 Berkas Perangkat Ajar Tervalidasi & Lembar Instrumen Supervisi',
      'bobot': 15.0,
    },
    {
      'role': 'WAKA_KURIKULUM',
      'judul': 'Validasi Bank Soal & Pelaksanaan Asesmen Sumatif (ASTS/ASAS)',
      'kategori': 'VALIDASI',
      'deskripsi': 'Telaah kisi-kisi dan butir soal standar HOTS, kunci jawaban, dan rubrik penilaian sebelum diunggah ke server Computer Based Test (CBT).',
      'output': 'Bank Soal 24 Mata Pelajaran Terverifikasi & POS Asesmen',
      'bobot': 15.0,
    },
    {
      'role': 'WAKA_KURIKULUM',
      'judul': 'Sinkronisasi Kurikulum Berbasis Industri Mitra (Astra Honda Motor)',
      'kategori': 'SINKRONISASI_INDUSTRI',
      'deskripsi': 'Penyelarasan kompetensi keahlian Teknik Sepeda Motor dengan kurikulum bengkel resmi AHASS agar siswa tersertifikasi industri.',
      'output': 'Dokumen Kurikulum Industri Bersama & Berita Acara Sinkronisasi',
      'bobot': 20.0,
    },
    {
      'role': 'WAKA_KURIKULUM',
      'judul': 'Verifikasi Nilai Rapor Digital & Rapat Pleno Kenaikan / Kelulusan',
      'kategori': 'PELAPORAN',
      'deskripsi': 'Merekapitulasi seluruh nilai capaian pembelajaran, kehadiran, dan ekstrakurikuler serta memimpin rapat pleno penetapan kelulusan.',
      'output': 'Buku Leger Nilai Terpadu & Rapor Digital Siswa 100% Sah',
      'bobot': 15.0,
    },

    // Kesiswaan
    {
      'role': 'WAKA_KESISWAAN',
      'judul': 'Operasi Penertiban Disiplin, Atribut & Kehadiran Gerbang RFID',
      'kategori': 'KEDISIPLINAN',
      'deskripsi': 'Memantau kedisiplinan pagi di gerbang sekolah, ketepatan waktu presensi tap kartu RFID, kerapian seragam, dan atribut kejuruan.',
      'output': 'Rekap Presensi Harian Siswa & Berita Acara Tindak Lanjut Siswa Terlambat',
      'bobot': 20.0,
    },
    {
      'role': 'WAKA_KESISWAAN',
      'judul': 'Latihan Dasar Kepemimpinan Siswa (LDKS) Pengurus OSIS & MPK',
      'kategori': 'PEMBINAAN_OSIS',
      'deskripsi': 'Menyelenggarakan pembekalan manajemen organisasi, kepemimpinan karakter, dan penyusunan program kerja tahunan OSIS SMK SAS.',
      'output': '45 Pengurus OSIS Terlantik, AD/ART OSIS, & Dokumentasi Foto/Video LDKS',
      'bobot': 20.0,
    },
    {
      'role': 'WAKA_KESISWAAN',
      'judul': 'Program Pembinaan Karakter & Penanganan Khusus Kolaboratif BK',
      'kategori': 'PEMBINAAN_KARAKTER',
      'deskripsi': 'Mengoordinasikan guru BK dan wali kelas dalam menangani kasus pelanggaran kedisiplinan, absensi kronis, serta pencegahan perundungan (anti-bullying).',
      'output': 'Buku Rekap Poin Pelanggaran, Surat Kesepakatan Ortu, & Laporan Kasus Selesai',
      'bobot': 20.0,
    },
    {
      'role': 'WAKA_KESISWAAN',
      'judul': 'Peringatan Hari Besar Nasional & Lomba Prestasi Non-Akademik',
      'kategori': 'PRESTASI',
      'deskripsi': 'Mengelola kepanitiaan upacara hari nasional, class meeting kejuaraan olahraga antarkelas, dan keikutsertaan lomba kesiswaan tingkat kabupaten/provinsi.',
      'output': 'Proposal, LPJ Keuangan Kegiatan, & Sertifikat Piagam Juara Siswa',
      'bobot': 20.0,
    },

    // Sarpras
    {
      'role': 'WAKA_SARPRAS',
      'judul': 'Inventarisasi Total Seluruh Aset Sekolah & Labeling Kode QR Aset',
      'kategori': 'INVENTARISASI',
      'deskripsi': 'Melakukan pendataan fisik, kondisi alat, nomor register, dan pemasangan stiker QR Code pada seluruh peralatan di kelas, laboratorium, dan bengkel TEFA.',
      'output': 'Buku Induk Inventaris Sarpras & Kartu Inventaris Ruangan (KIR) Terbaru',
      'bobot': 25.0,
    },
    {
      'role': 'WAKA_SARPRAS',
      'judul': 'Audit Kelaikan Fasilitas Pembelajaran & Standar Keselamatan K3',
      'kategori': 'K3_FASILITAS',
      'deskripsi': 'Inspeksi berkala kelengkapan APAR pemadam api, kotak P3K, jalur evakuasi darurat, instalasi kelistrikan 3 phase, dan ventilasi bengkel sepeda motor.',
      'output': 'Checklist Kelaikan K3 & Berita Acara Uji Beban Instalasi Bengkel',
      'bobot': 25.0,
    },
    {
      'role': 'WAKA_SARPRAS',
      'judul': 'Pemeliharaan Rutin Gedung, Sanitasi Air, & Jaringan Listrik',
      'kategori': 'PEMELIHARAAN',
      'deskripsi': 'Mengkoordinasikan perbaikan sarana rusak ringan, kebersihan toilet sekolah, pengurasan tandon air, dan perawatan pendingin AC laboratorium.',
      'output': 'Logbook Pemeliharaan Harian & Kwitansi Belanja Suku Cadang Perbaikan',
      'bobot': 25.0,
    },
    {
      'role': 'WAKA_SARPRAS',
      'judul': 'Pengajuan Usulan Pengadaan Alat Praktik Vokasi & Bahan Praktik Siswa',
      'kategori': 'PENGADAAN',
      'deskripsi': 'Menyusun Rencana Kebutuhan Sarana Sekolah (RKSS) untuk pengadaan unit simulator motor injeksi, dongkrak hidrolik, dan server jaringan baru.',
      'output': 'Dokumen RKSS Pengadaan Alat Praktik & Surat Perjanjian Vendor Suplier',
      'bobot': 25.0,
    },

    // Humas
    {
      'role': 'WAKA_HUMAS',
      'judul': 'Penjajakan & Perpanjangan Nota Kesepahaman (MoU) Mitra Industri',
      'kategori': 'MOU_INDUSTRI',
      'deskripsi': 'Mengadakan kunjungan kemitraan kerja sama ke bengkel resmi AHASS, PT Telekomunikasi, dan industri manufaktur untuk kuota magang PKL dan rekrutmen kerja.',
      'output': 'Naskah MoU Bertanda Tangan Bermaterai & Daftar Alokasi Kuota Magang Siswa',
      'bobot': 25.0,
    },
    {
      'role': 'WAKA_HUMAS',
      'judul': 'Penelusuran Alumni (Tracer Study) & Layanan Job Matching BKK',
      'kategori': 'TRACER_STUDY',
      'deskripsi': 'Memetakan status keterserapan lulusan (Bekerja, Melanjutkan Pendidikan, Wirausaha - BMW) melalui sistem formulir daring BKK dan penyaluran lowongan kerja.',
      'output': 'Laporan Persentase Keterserapan Alumni (>80% Bekerja) & Bukti Kontrak Kerja',
      'bobot': 25.0,
    },
    {
      'role': 'WAKA_HUMAS',
      'judul': 'Penyelenggaraan Kunjungan Industri (KI) Siswa Kelas X ke Pabrik Rekanan',
      'kategori': 'KUNJUNGAN_INDUSTRI',
      'deskripsi': 'Merencanakan rute edukatif, perizinan perusahaan manufaktur otomotif, transportasi armada bus, dan pembekalan materi sebelum keberangkatan siswa.',
      'output': 'Laporan Pelaksanaan KI, Sertifikat Kunjungan dari Perusahaan, & Dokumentasi',
      'bobot': 25.0,
    },

    // Kaprodi
    {
      'role': 'KAPRODI',
      'judul': 'Sinkronisasi Kurikulum Kejuruan Bersama Praktisi Industri Rekanan',
      'kategori': 'SINKRONISASI_PRODI',
      'deskripsi': 'Mengundang kepala mekanik AHASS atau praktisi jaringan untuk menyelaraskan modul praktik siswa dengan SOP bengkel modern.',
      'output': 'Dokumen Penyelarasan Modul Praktik & Berita Acara Verifikasi Industri',
      'bobot': 25.0,
    },
    {
      'role': 'KAPRODI',
      'judul': 'Uji Kompetensi Keahlian (UKK) & Sertifikasi Profesi Siswa LSP-P1',
      'kategori': 'UKK_SERTIFIKASI',
      'deskripsi': 'Menyiapkan materi uji sertifikasi teknisi sepeda motor / teknisi jaringan, penguji eksternal dari industri, dan administrasi penerbitan sertifikat BNSP.',
      'output': 'Daftar Nilai UKK Industri, Berita Acara Asesmen, & Sertifikat BNSP/LSP Siswa',
      'bobot': 25.0,
    },
    {
      'role': 'KAPRODI',
      'judul': 'Monitoring & Evaluasi Praktik Kerja Lapangan (PKL) Siswa di DU/DI',
      'kategori': 'MONITORING_PKL',
      'deskripsi': 'Kunjungan supervisi berkala ke tempat kerja siswa magang, memeriksa jurnal kegiatan harian, dan evaluasi kepuasan pembimbing industri.',
      'output': 'Lembar Penilaian PKL Pembimbing DU/DI & Dokumentasi Monitoring Siswa',
      'bobot': 25.0,
    },

    // Wali Kelas
    {
      'role': 'WALI_KELAS',
      'judul': 'Pembentukan Struktur Pengurus Kelas, Tata Tertib & Denah Tempat Duduk',
      'kategori': 'PENGELOLAAN_KELAS',
      'deskripsi': 'Memandu pemilihan ketua kelas, sekretaris, bendahara, seksi piket, menyepakati tata tertib kelas, dan rotasi denah duduk berkala.',
      'output': 'Papan Struktur Organisasi Kelas, Denah Duduk, & Daftar Jadwal Piket Harian',
      'bobot': 25.0,
    },
    {
      'role': 'WALI_KELAS',
      'judul': 'Bimbingan Wali Kelas & Kunjungan Rumah (Home Visit) Siswa',
      'kategori': 'HOME_VISIT',
      'deskripsi': 'Melakukan pendampingan personal bagi siswa yang mengalami kesulitan belajar atau memiliki catatan ketidakhadiran dengan berkunjung ke rumah orang tua.',
      'output': 'Surat Tugas Home Visit, Lembar Wawancara Wali Murid, & Foto Bersama Ortu',
      'bobot': 25.0,
    },
    {
      'role': 'WALI_KELAS',
      'judul': 'Penginputan Catatan Perkembangan Sikap & Verifikasi Leger Rapor',
      'kategori': 'RAPOR_KELAS',
      'deskripsi': 'Menyusun deskripsi capaian kompetensi sikap spiritual dan sosial serta memastikan seluruh guru mapel telah menginput nilai sebelum cetak rapor.',
      'output': 'Buku Leger Lengkap Kelas Bimbingan & Catatan Karakter Tiap Siswa',
      'bobot': 25.0,
    },
    {
      'role': 'WALI_KELAS',
      'judul': 'Pencetakan & Pembagian Buku Rapor Semester Bersama Wali Murid',
      'kategori': 'BAGI_RAPOR',
      'deskripsi': 'Melaksanakan pembagian buku laporan pendidikan secara luring dengan mengundang orang tua siswa serta memberikan arahan evaluasi hasil belajar.',
      'output': 'Daftar Hadir Orang Tua Penerima Rapor, Tanda Terima, & Foto Kegiatan',
      'bobot': 25.0,
    },

    // Guru Mapel
    {
      'role': 'GURU',
      'judul': 'Penyusunan Modul Ajar / RPP Berdiferensiasi & Bahan Tayang Multimedia',
      'kategori': 'ADMINISTRASI_GURU',
      'deskripsi': 'Menyiapkan modul ajar terintegrasi literasi digital, lembar kerja peserta didik (LKPD), dan media presentasi interaktif untuk semester berjalan.',
      'output': 'Modul Ajar Lengkap 1 Semester & Arsip Lembar Kerja Siswa (LKPD)',
      'bobot': 20.0,
    },
    {
      'role': 'GURU',
      'judul': 'Pelaksanaan Penilaian Formatif, Remedial & Pengayaan Terstruktur',
      'kategori': 'ASESMEN_GURU',
      'deskripsi': 'Melaksanakan kuis harian, analisis ketercapaian tujuan pembelajaran, serta memberikan bimbingan remedial bagi siswa yang belum mencapai KKTP.',
      'output': 'Daftar Nilai Formatif, Program Remedial / Pengayaan, & Soal Perbaikan',
      'bobot': 20.0,
    },
    {
      'role': 'GURU',
      'judul': 'Penginputan Nilai Harian & Kehadiran Siswa ke Sistem Digital Tepat Waktu',
      'kategori': 'E-RAPOR_GURU',
      'deskripsi': 'Memperbarui rekapitulasi presensi per jam pelajaran dan mengunggah nilai tugas, portofolio, serta tes ke database rapor aplikasi sebelum batas akhir.',
      'output': 'Nilai Akhir 100% Terunggah di Sistem SIM SAS & Rangkuman KBM',
      'bobot': 20.0,
    },

    // Guru BK
    {
      'role': 'GURU_BK',
      'judul': 'Pemetaan Asesmen Kebutuhan & Penyusunan Program Layanan BK',
      'kategori': 'PROGRAM_BK',
      'deskripsi': 'Membagikan angket sosiometri dan inventori tugas perkembangan untuk memetakan potensi masalah akademik, sosial, dan karir seluruh siswa.',
      'output': 'Peta Kebutuhan Siswa, Matriks Masalah, & Program Kerja BK Tahunan',
      'bobot': 30.0,
    },
    {
      'role': 'GURU_BK',
      'judul': 'Layanan Bimbingan Klasikal, Konseling Individu & Konferensi Kasus',
      'kategori': 'KONSELING_BK',
      'deskripsi': 'Memberikan layanan bimbingan karir di kelas, pendampingan konseling privat, dan memimpin konferensi kasus bersama wali kelas jika dibutuhkan.',
      'output': 'Buku Rekam Konseling Kasus Rahasia, Berita Acara Kesepakatan, & RTL Bimbingan',
      'bobot': 35.0,
    },

    // Lab & Bengkel
    {
      'role': 'KEPALA_LAB',
      'judul': 'Penyusunan Jadwal Penggunaan Lab Komputer & Bengkel TEFA',
      'kategori': 'MANAJEMEN_LAB',
      'deskripsi': 'Mengatur alokasi giliran jam praktikum antarkelas, SOP pemakaian alat mesin, dan pembagian alat tangan (tools box) agar tertib tanpa bentrok.',
      'output': 'Jadwal Pemakaian Lab/Bengkel Terpublikasi & Papan Standar Operasional Prosedur',
      'bobot': 30.0,
    },
    {
      'role': 'KEPALA_LAB',
      'judul': 'Perawatan Preventif Perangkat PC, Jaringan LAN & Unit Mesin Praktik',
      'kategori': 'MAINTENANCE_LAB',
      'deskripsi': 'Pembersihan debu motherboard, update antivirus/sistem operasi, kalibrasi scanner injeksi motor, dan penggantian oli berkala unit motor praktik.',
      'output': 'Kartu Riwayat Servis Mesin (Maintenance Card) & Berita Acara Kalibrasi Alat',
      'bobot': 35.0,
    },

    // KTU
    {
      'role': 'KTU',
      'judul': 'Pengelolaan Agenda Verbal Persuratan Resmi & Disposisi Surat Digital',
      'kategori': 'PERSURATAN_TU',
      'deskripsi': 'Mencatat nomor agenda surat masuk dari dinas/mitra, menyajikan draf disposisi ke Kepala Sekolah, dan mengarsipkan surat keluar secara rapi.',
      'output': 'Buku Agenda Surat Masuk/Keluar Elektronik & Berkas Arsip Tertata Rapi',
      'bobot': 30.0,
    },
    {
      'role': 'KTU',
      'judul': 'Verifikasi & Sinkronisasi Berkala Data Pokok Pendidikan (Dapodik)',
      'kategori': 'DAPODIK_TU',
      'deskripsi': 'Memastikan kelengkapan data siswa, rombongan belajar, penugasan GTK, dan data sarana prasarana sekolah 100% valid tanpa residu invalid di Dapodik.',
      'output': 'Berita Acara Sinkronisasi Dapodik Kemdikbudristek Resmi Berhasil',
      'bobot': 35.0,
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialRole != null && widget.initialRole!.isNotEmpty) {
      _selectedRole = widget.initialRole!;
    }
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final roleQuery = _selectedRole != 'SEMUA' ? '&roleJabatan=$_selectedRole' : '';
      final statusQuery = _filterMode == 'BUTUH_VALIDASI' ? '&status=MENUNGGU_VALIDASI' : '';

      final res = await ApiClient.dio.get('/tugas-tambahan?tahunAjaran=2026/2027$roleQuery$statusQuery');

      if (res.data != null && res.data['success'] == true && res.data['data'] != null) {
        if (!mounted) return;
        setState(() {
          _summary = res.data['data']['summary'];
          _tasks = res.data['data']['tasks'] ?? [];
          _isLoading = false;
        });
      } else {
        throw Exception(res.data?['message'] ?? 'Gagal memuat tugas tambahan');
      }

      // Muat daftar GTK di latar belakang untuk kemudahan dropdown penugasan
      _loadGtkList();
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memuat data tugas: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadGtkList() async {
    try {
      final res = await ApiClient.dio.get('/master?category=guru');
      if (res.data != null && res.data['success'] == true && res.data['data'] != null) {
        final raw = res.data['data']['gtk'] as List? ?? [];
        if (mounted) {
          setState(() {
            _gtkList = raw;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetch gtk list: $e');
    }
  }

  // 1. Mulai Tugas
  Future<void> _handleMulaiTugas(dynamic task) async {
    try {
      final res = await ApiClient.dio.post('/tugas-tambahan/${task['id']}/mulai');
      if (res.data != null && res.data['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res.data['message'] ?? 'Tugas resmi dimulai'),
              backgroundColor: const Color(0xFF107C41),
            ),
          );
        }
        _loadData();
      } else {
        throw Exception(res.data?['message'] ?? 'Gagal memulai tugas');
      }
    } catch (e) {
      String err = e.toString();
      if (e is DioException) {
        err = e.response?.data?['message']?.toString() ?? e.message ?? err;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    }
  }

  // 2. Dialog Pelaporan Bukti Fisik
  void _showSubmitDialog(dynamic task) {
    final laporanController = TextEditingController(text: task['laporanHasil'] ?? '');
    final videoLinkController = TextEditingController(text: task['buktiFisikVideoLink'] ?? '');
    String buktiFisikType = task['buktiFisikType'] ?? 'FOTO';
    String? buktiFisikUrl = task['buktiFisikUrl'];
    String? namaFileBukti = task['namaFileBukti'];
    bool isUploading = false;
    String? uploadErr;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF107C41).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.cloud_upload_rounded, color: Color(0xFF107C41), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Laporan & Bukti Fisik Tugas',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '#${task['urutan']}: ${task['judulTugas']}',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                      // Petunjuk Kepatuhan
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3A8A).withOpacity(0.06),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF1E3A8A).withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.verified_user_outlined, color: Color(0xFF1E3A8A), size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Ketentuan Pimpinan: Sertakan ringkasan laporan hasil pengerjaan serta minimal 1 bukti fisik nyata (Foto Kegiatan, Dokumen PDF, atau Video) agar dapat disetujui Kepala Sekolah.',
                                style: TextStyle(fontSize: 11, color: Colors.blue.shade900),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text('Uraian Laporan Pelaksanaan *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: laporanController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Tuliskan rincian hasil pengerjaan, capaian output, dan catatan pelaksanaan...',
                          hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text('Pilihan Bukti Fisik Kegiatan *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ChoiceChip(
                            avatar: const Icon(Icons.photo_camera, size: 16),
                            label: const Text('Foto Dokumentasi'),
                            selected: buktiFisikType == 'FOTO',
                            onSelected: (val) => setModalState(() => buktiFisikType = 'FOTO'),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            avatar: const Icon(Icons.picture_as_pdf, size: 16),
                            label: const Text('Dokumen PDF'),
                            selected: buktiFisikType == 'DOKUMEN',
                            onSelected: (val) => setModalState(() => buktiFisikType = 'DOKUMEN'),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            avatar: const Icon(Icons.video_library, size: 16),
                            label: const Text('Tautan Video'),
                            selected: buktiFisikType == 'VIDEO_LINK',
                            onSelected: (val) => setModalState(() => buktiFisikType = 'VIDEO_LINK'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (buktiFisikType == 'VIDEO_LINK') ...[
                        const Text('Tautan Video Dokumentasi (YouTube / Google Drive)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: videoLinkController,
                          decoration: InputDecoration(
                            hintText: 'https://youtu.be/... atau link Google Drive',
                            hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                            prefixIcon: const Icon(Icons.link, size: 18),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ] else ...[
                        // Kotak Unggah Berkas Universal (Foto / PDF)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                          ),
                          child: Column(
                            children: [
                              if (buktiFisikUrl != null && buktiFisikUrl!.isNotEmpty) ...[
                                Row(
                                  children: [
                                    Icon(
                                      buktiFisikType == 'FOTO' ? Icons.image_rounded : Icons.description_rounded,
                                      color: const Color(0xFF107C41),
                                      size: 32,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            namaFileBukti ?? 'Berkas Terunggah',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const Text('Siap dilampirkan ke laporan', style: TextStyle(fontSize: 10, color: Colors.green)),
                                        ],
                                      ),
                                    ),
                                    TextButton.icon(
                                      onPressed: () => setModalState(() {
                                        buktiFisikUrl = null;
                                        namaFileBukti = null;
                                      }),
                                      icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                                      label: const Text('Ganti', style: TextStyle(color: Colors.red, fontSize: 11)),
                                    ),
                                  ],
                                ),
                              ] else ...[
                                Icon(
                                  buktiFisikType == 'FOTO' ? Icons.add_a_photo_outlined : Icons.upload_file_outlined,
                                  size: 40,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  buktiFisikType == 'FOTO'
                                      ? 'Pilih Foto Kegiatan (.jpg, .png)'
                                      : 'Pilih Berkas Laporan (.pdf, .docx, .xlsx)',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 10),
                                ElevatedButton.icon(
                                  onPressed: isUploading
                                      ? null
                                      : () async {
                                          setModalState(() {
                                            isUploading = true;
                                            uploadErr = null;
                                          });
                                          try {
                                            final picked = await pickUniversalFile(
                                              allowedExtensions: buktiFisikType == 'FOTO'
                                                  ? ['jpg', 'jpeg', 'png']
                                                  : ['pdf', 'doc', 'docx', 'xlsx', 'xls'],
                                            );
                                            if (picked != null) {
                                              final base64Data = 'data:${buktiFisikType == 'FOTO' ? 'image/jpeg' : 'application/pdf'};base64,${base64Encode(picked.bytes)}';
                                              final uploadRes = await ApiClient.dio.post('/upload', data: {
                                                'base64': base64Data,
                                                'filename': picked.name,
                                              });
                                              if (uploadRes.data != null && uploadRes.data['success'] == true) {
                                                setModalState(() {
                                                  buktiFisikUrl = uploadRes.data['data']['url'];
                                                  namaFileBukti = picked.name;
                                                  isUploading = false;
                                                });
                                              } else {
                                                throw Exception('Gagal mengunggah berkas ke server');
                                              }
                                            } else {
                                              setModalState(() => isUploading = false);
                                            }
                                          } catch (uErr) {
                                            setModalState(() {
                                              isUploading = false;
                                              uploadErr = uErr.toString();
                                            });
                                          }
                                        },
                                  icon: isUploading
                                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                      : const Icon(Icons.file_upload, size: 16),
                                  label: Text(isUploading ? 'Mengunggah Berkas...' : 'Pilih Berkas Sekarang', style: const TextStyle(fontSize: 12)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1E3A8A),
                                    foregroundColor: Colors.white,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                                if (uploadErr != null) ...[
                                  const SizedBox(height: 8),
                                  Text(uploadErr!, style: const TextStyle(color: Colors.red, fontSize: 11), textAlign: TextAlign.center),
                                ],
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    final lap = laporanController.text.trim();
                    if (lap.length < 5) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Laporan hasil wajib diisi minimal 5 karakter.'), backgroundColor: Colors.orange),
                      );
                      return;
                    }

                    final vid = videoLinkController.text.trim();
                    if ((buktiFisikUrl == null || buktiFisikUrl!.isEmpty) && vid.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Wajib menyertakan bukti fisik foto/dokumen atau link video.'), backgroundColor: Colors.red),
                      );
                      return;
                    }

                    try {
                      final submitRes = await ApiClient.dio.post('/tugas-tambahan/${task['id']}/submit', data: {
                        'laporanHasil': lap,
                        'buktiFisikUrl': buktiFisikUrl,
                        'buktiFisikType': buktiFisikType,
                        'buktiFisikVideoLink': vid.isNotEmpty ? vid : null,
                        'namaFileBukti': namaFileBukti,
                      });

                      if (submitRes.data != null && submitRes.data['success'] == true) {
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(submitRes.data['message'] ?? 'Laporan & bukti fisik berhasil dikirim ke Kepala Sekolah'),
                              backgroundColor: const Color(0xFF107C41),
                            ),
                          );
                        }
                        _loadData();
                      } else {
                        throw Exception(submitRes.data?['message'] ?? 'Gagal menyerahkan laporan');
                      }
                    } catch (sErr) {
                      String errMsg = sErr.toString();
                      if (sErr is DioException) {
                        errMsg = sErr.response?.data?['message']?.toString() ?? sErr.message ?? errMsg;
                      }
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(content: Text(errMsg), backgroundColor: Colors.red),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: const Text('Kirim ke Kepala Sekolah', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF107C41),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 3. Meja Validasi Cepat Khusus Kepala Sekolah / Pimpinan
  void _showValidasiDialog(dynamic task) {
    double nilai = task['nilaiSkor']?.toDouble() ?? 95.0;
    final catatanController = TextEditingController(
      text: task['catatanValidasi'] ?? 'Hasil pengerjaan dan bukti fisik telah diverifikasi dan disetujui sesuai standar mutu sekolah.',
    );

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setValState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.verified_rounded, color: Color(0xFF0F172A), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Meja Validasi Kepala Sekolah', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text(
                          'Urutan #${task['urutan']}: ${task['judulTugas']}',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                      // Ringkasan Laporan Guru / Subordinat
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.person_pin, size: 16, color: Color(0xFF1E3A8A)),
                                const SizedBox(width: 6),
                                Text(
                                  'Pelaksana: ${task['gtk'] != null ? task['gtk']['namaLengkap'] : 'Divisi ${task['roleJabatan']}'}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E3A8A)),
                                ),
                              ],
                            ),
                            const Divider(height: 16),
                            const Text('Laporan Hasil Pekerjaan:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black87)),
                            const SizedBox(height: 4),
                            Text(task['laporanHasil'] ?? '-', style: const TextStyle(fontSize: 12, height: 1.4)),
                            const SizedBox(height: 10),

                            // Lampiran Bukti Fisik
                            const Text('Bukti Fisik Nyata:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black87)),
                            const SizedBox(height: 6),
                            if (task['buktiFisikUrl'] != null && task['buktiFisikUrl'].toString().isNotEmpty)
                              InkWell(
                                onTap: () async {
                                  final uri = Uri.parse(task['buktiFisikUrl']);
                                  if (await canLaunchUrl(uri)) {
                                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.green.shade300),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.attachment_rounded, size: 16, color: Color(0xFF107C41)),
                                      const SizedBox(width: 6),
                                      Text(
                                        task['namaFileBukti'] ?? 'Buka Berkas Bukti',
                                        style: const TextStyle(fontSize: 11, color: Color(0xFF107C41), fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            if (task['buktiFisikVideoLink'] != null && task['buktiFisikVideoLink'].toString().isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: InkWell(
                                  onTap: () async {
                                    final uri = Uri.parse(task['buktiFisikVideoLink']);
                                    if (await canLaunchUrl(uri)) {
                                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.red.shade300),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.video_library_rounded, size: 16, color: Colors.red),
                                        const SizedBox(width: 6),
                                        Text(
                                          task['buktiFisikVideoLink'],
                                          style: const TextStyle(fontSize: 11, color: Colors.blue, decoration: TextDecoration.underline),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Quick Score Selector
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Nilai Skor Kinerja (0 - 100):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: const Color(0xFF107C41).withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                            child: Text(
                              '${nilai.toInt()} / 100',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF107C41), fontSize: 15),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // 1-Tap Score Presets
                      Row(
                        children: [
                          _buildQuickScoreButton(100, '100 (Sempurna)', nilai, (v) => setValState(() => nilai = v)),
                          const SizedBox(width: 6),
                          _buildQuickScoreButton(95, '95 (Amat Baik)', nilai, (v) => setValState(() => nilai = v)),
                          const SizedBox(width: 6),
                          _buildQuickScoreButton(90, '90 (Baik)', nilai, (v) => setValState(() => nilai = v)),
                          const SizedBox(width: 6),
                          _buildQuickScoreButton(80, '80 (Cukup)', nilai, (v) => setValState(() => nilai = v)),
                        ],
                      ),
                      const SizedBox(height: 8),

                      Slider(
                        value: nilai,
                        min: 50,
                        max: 100,
                        divisions: 50,
                        activeColor: const Color(0xFF107C41),
                        onChanged: (val) => setValState(() => nilai = val),
                      ),
                      const SizedBox(height: 10),

                      const Text('Catatan Apresiasi / Arahan Pimpinan:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: catatanController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: 'Tuliskan catatan apresiasi atau pembinaan...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      final revRes = await ApiClient.dio.post('/tugas-tambahan/${task['id']}/validasi', data: {
                        'status': 'PERLU_REVISI',
                        'catatanValidasi': catatanController.text.trim(),
                      });
                      if (revRes.data != null && revRes.data['success'] == true) {
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(content: Text('Tugas dikembalikan dengan status PERLU REVISI.'), backgroundColor: Colors.orange),
                          );
                        }
                        _loadData();
                      }
                    } catch (rErr) {
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(SnackBar(content: Text('Error: $rErr'), backgroundColor: Colors.red));
                      }
                    }
                  },
                  icon: const Icon(Icons.assignment_return, size: 16, color: Colors.orange),
                  label: const Text('Minta Revisi', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.orange)),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    try {
                      final accRes = await ApiClient.dio.post('/tugas-tambahan/${task['id']}/validasi', data: {
                        'status': 'DISETUJUI',
                        'nilaiSkor': nilai,
                        'catatanValidasi': catatanController.text.trim(),
                      });

                      if (accRes.data != null && accRes.data['success'] == true) {
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(accRes.data['data']['message'] ?? 'Tugas disetujui & kunci tugas berikutnya terbuka!'),
                              backgroundColor: const Color(0xFF107C41),
                              duration: const Duration(seconds: 4),
                            ),
                          );
                        }
                        _loadData();
                      }
                    } catch (aErr) {
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(SnackBar(content: Text('Error: $aErr'), backgroundColor: Colors.red));
                      }
                    }
                  },
                  icon: const Icon(Icons.check_circle, size: 16),
                  label: const Text('Setujui & Buka Tugas Berikutnya', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF107C41), foregroundColor: Colors.white),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildQuickScoreButton(double score, String label, double currentScore, Function(double) onSelect) {
    final isSelected = currentScore == score;
    return Expanded(
      child: InkWell(
        onTap: () => onSelect(score),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF107C41) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? const Color(0xFF107C41) : Colors.grey.shade300),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 4. Modal Beri Tugas Baru oleh Kepala Sekolah (2 Tab: Template Cepat vs Kustom)
  void _showAddTaskWizard() {
    int currentTab = 0; // 0 = Template Standar, 1 = Kustom
    String selectedRole = _selectedRole != 'SEMUA' ? _selectedRole : 'WAKA_KURIKULUM';
    String? selectedGtkId;
    String assignTargetType = 'ROLE'; // 'ROLE' atau 'GTK'

    // Form Kustom Controller
    final judulController = TextEditingController();
    final deskripsiController = TextEditingController();
    final targetController = TextEditingController();
    final bobotController = TextEditingController(text: '15');

    // Selected template jika dari katalog
    Map<String, dynamic>? selectedTemplate;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setWizardState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF107C41).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.assignment_ind_rounded, color: Color(0xFF107C41), size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Penugasan Jobdesk oleh Kepala Sekolah', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('Delegasikan tugas ke seluruh divisi atau guru/staf spesifik', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 650,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Segmented Wizard Selector
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              avatar: const Icon(Icons.flash_on, size: 16),
                              label: const Text('⚡ Pilih dari Template Standar SMK (1 Klik)'),
                              selected: currentTab == 0,
                              selectedColor: const Color(0xFF107C41),
                              labelStyle: TextStyle(color: currentTab == 0 ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 11),
                              onSelected: (val) => setWizardState(() => currentTab = 0),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              avatar: const Icon(Icons.edit_note, size: 16),
                              label: const Text('✍️ Buat Tugas Khusus / Kustom'),
                              selected: currentTab == 1,
                              selectedColor: const Color(0xFF1E3A8A),
                              labelStyle: TextStyle(color: currentTab == 1 ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 11),
                              onSelected: (val) => setWizardState(() => currentTab = 1),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),

                      // PILIHAN PENERIMA TUGAS (BERLAKU DI KEDUA TAB)
                      const Text('Penerima Tugas / Penanggung Jawab *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              title: const Text('Seluruh Divisi / Jabatan', style: TextStyle(fontSize: 12)),
                              value: 'ROLE',
                              groupValue: assignTargetType,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              onChanged: (val) => setWizardState(() => assignTargetType = val!),
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              title: const Text('Guru / Staf Tertentu (Spesifik)', style: TextStyle(fontSize: 12)),
                              value: 'GTK',
                              groupValue: assignTargetType,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              onChanged: (val) => setWizardState(() => assignTargetType = val!),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      if (assignTargetType == 'ROLE') ...[
                        DropdownButtonFormField<String>(
                          value: selectedRole,
                          decoration: InputDecoration(
                            labelText: 'Pilih Divisi / Jabatan Sasaran',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          items: _roleTabs.where((r) => r['key'] != 'SEMUA').map((r) {
                            return DropdownMenuItem<String>(
                              value: r['key'],
                              child: Row(
                                children: [
                                  Icon(r['icon'] as IconData, size: 16, color: const Color(0xFF1E3A8A)),
                                  const SizedBox(width: 8),
                                  Text(r['label']!),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) => setWizardState(() {
                            selectedRole = val ?? 'WAKA_KURIKULUM';
                            selectedTemplate = null;
                          }),
                        ),
                      ] else ...[
                        DropdownButtonFormField<String>(
                          value: selectedGtkId,
                          decoration: InputDecoration(
                            labelText: 'Pilih Guru / Pegawai Pelaksana (${_gtkList.length} GTK)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          items: _gtkList.map((g) {
                            return DropdownMenuItem<String>(
                              value: g['id'].toString(),
                              child: Text(
                                '${g['namaLengkap'] ?? g['nama']} (${g['jabatan'] ?? 'GTK'})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) => setWizardState(() {
                            selectedGtkId = val;
                            // Set role sesuai jabatan GTK
                            final found = _gtkList.firstWhere((element) => element['id'] == val, orElse: () => null);
                            if (found != null && found['jabatan'] != null) {
                              selectedRole = found['jabatan'].toString().toUpperCase();
                              if (!_roleTabs.any((t) => t['key'] == selectedRole)) {
                                selectedRole = 'GURU';
                              }
                            }
                          }),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // TAB 0: TEMPLATE STANDAR 1-KLIK
                      if (currentTab == 0) ...[
                        const Text('Pilih dari Daftar Template Standar SMK SAS:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(height: 6),
                        Builder(
                          builder: (context) {
                            final filteredTemplates = _standardCatalog.where((t) => t['role'] == selectedRole).toList();
                            if (filteredTemplates.isEmpty) {
                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(8)),
                                child: Text('Belum ada template khusus untuk $selectedRole, silakan gunakan tab "Buat Tugas Kustom".', style: const TextStyle(fontSize: 11)),
                              );
                            }
                            return DropdownButtonFormField<Map<String, dynamic>>(
                              value: selectedTemplate,
                              isExpanded: true,
                              decoration: InputDecoration(
                                hintText: 'Pilih tugas standar...',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                              items: filteredTemplates.map((t) {
                                return DropdownMenuItem<Map<String, dynamic>>(
                                  value: t,
                                  child: Text(
                                    t['judul'],
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) => setWizardState(() => selectedTemplate = val),
                            );
                          },
                        ),
                        if (selectedTemplate != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF107C41).withOpacity(0.08),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFF107C41).withOpacity(0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.task_alt, size: 16, color: Color(0xFF107C41)),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        selectedTemplate!['judul'],
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF107C41)),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
                                      child: Text('Bobot: ${selectedTemplate!['bobot']}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(selectedTemplate!['deskripsi'], style: const TextStyle(fontSize: 11, height: 1.3)),
                                const SizedBox(height: 6),
                                Text('Target Luaran: ${selectedTemplate!['output']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF1E3A8A))),
                              ],
                            ),
                          ),
                        ],
                      ] else ...[
                        // TAB 1: FORM KUSTOM LENGKAP
                        const Text('Judul Tugas Tambahan / Jobdesk *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: judulController,
                          decoration: InputDecoration(
                            hintText: 'Misal: Tim Sukses Akreditasi Perpustakaan 2026',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.all(12),
                          ),
                        ),
                        const SizedBox(height: 12),

                        const Text('Deskripsi & Prosedur Pengerjaan *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: deskripsiController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Jelaskan instruksi teknis yang harus diselesaikan pelaksana...',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.all(12),
                          ),
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Target Hasil / Luaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: targetController,
                                    decoration: InputDecoration(
                                      hintText: 'Misal: Dokumen LPJ & Berita Acara',
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.all(12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 1,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Bobot KPI (%)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: bobotController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                      contentPadding: const EdgeInsets.all(12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                ElevatedButton.icon(
                  onPressed: () async {
                    String finalJudul = '';
                    String finalDeskripsi = '';
                    String finalTarget = '';
                    double finalBobot = 15.0;

                    if (currentTab == 0) {
                      if (selectedTemplate == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Silakan pilih salah satu template dari daftar terlebih dahulu'), backgroundColor: Colors.orange),
                        );
                        return;
                      }
                      finalJudul = selectedTemplate!['judul'];
                      finalDeskripsi = selectedTemplate!['deskripsi'];
                      finalTarget = selectedTemplate!['output'];
                      finalBobot = (selectedTemplate!['bobot'] as num).toDouble();
                    } else {
                      finalJudul = judulController.text.trim();
                      finalDeskripsi = deskripsiController.text.trim();
                      finalTarget = targetController.text.trim();
                      finalBobot = double.tryParse(bobotController.text) ?? 15.0;

                      if (finalJudul.isEmpty || finalDeskripsi.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Judul dan deskripsi tugas wajib diisi'), backgroundColor: Colors.orange),
                        );
                        return;
                      }
                    }

                    if (assignTargetType == 'GTK' && selectedGtkId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Silakan pilih nama guru/staf penerima tugas'), backgroundColor: Colors.orange),
                      );
                      return;
                    }

                    try {
                      final addRes = await ApiClient.dio.post('/tugas-tambahan', data: {
                        'roleJabatan': selectedRole,
                        'gtkId': assignTargetType == 'GTK' ? selectedGtkId : null,
                        'judulTugas': finalJudul,
                        'deskripsi': finalDeskripsi,
                        'targetOutput': finalTarget,
                        'bobotKpi': finalBobot,
                      });

                      if (addRes.data != null && addRes.data['success'] == true) {
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text(addRes.data['message']), backgroundColor: const Color(0xFF107C41)),
                          );
                        }
                        _loadData();
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
                      }
                    }
                  },
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: const Text('Tugaskan Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF107C41), foregroundColor: Colors.white),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filter tugas sesuai tab mode (SEMUA, BUTUH_VALIDASI, AKTIF, DISETUJUI)
    final filteredTasks = _tasks.where((t) {
      if (_filterMode == 'BUTUH_VALIDASI') return t['status'] == 'MENUNGGU_VALIDASI';
      if (_filterMode == 'AKTIF') return t['status'] == 'TERBUKA' || t['status'] == 'SEDANG_DIKERJAKAN' || t['status'] == 'PERLU_REVISI';
      if (_filterMode == 'DISETUJUI') return t['status'] == 'DISETUJUI';
      return true;
    }).toList();

    final pendingCount = _summary?['menungguValidasi'] ?? 0;
    final totalCount = _summary?['totalTugas'] ?? _tasks.length;
    final approvedCount = _summary?['disetujui'] ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Manajemen Tugas & Jobdesk Sekuensial', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('Penugasan Pimpinan, Eksekusi Berurutan & Validasi Bukti Fisik', style: TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        actions: [
          // Tombol Toggle Ringkasan KPI
          IconButton(
            icon: Icon(_showKpiSummary ? Icons.analytics : Icons.analytics_outlined),
            tooltip: 'Tampilkan/Sembunyikan KPI Tahunan',
            onPressed: () => setState(() => _showKpiSummary = !_showKpiSummary),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan Data',
            onPressed: _loadData,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: _showAddTaskWizard,
              icon: const Icon(Icons.add_task, size: 16),
              label: const Text('Beri Tugas Baru', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF107C41),
                foregroundColor: Colors.white,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _loadData, child: const Text('Coba Lagi')),
                    ],
                  ),
                )
              : ResponsiveContainer(
                  maxWidth: 1200,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Banner Pimpinan & Mode Switcher
                      _buildHeaderBanner(),
                      const SizedBox(height: 12),

                      // Kartu Metrik KPI (Collapsible)
                      if (_showKpiSummary) ...[
                        _buildKpiHeaderCard(),
                        const SizedBox(height: 12),
                      ],

                      // Tab View Filter Mode (SEMUA, BUTUH_VALIDASI, AKTIF, DISETUJUI)
                      _buildFilterModeTabs(totalCount, pendingCount, approvedCount),
                      const SizedBox(height: 12),

                      // Horizontal Role Category Bar
                      _buildRoleFilterTabs(),
                      const SizedBox(height: 16),

                      // Daftar Tugas dengan Stepper Visual
                      if (filteredTasks.isEmpty)
                        Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: const EdgeInsets.all(40),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(
                                    _filterMode == 'BUTUH_VALIDASI' ? Icons.check_circle_outline : Icons.assignment_outlined,
                                    size: 48,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _filterMode == 'BUTUH_VALIDASI'
                                        ? 'Semua tugas telah tervalidasi! Tidak ada antrean review saat ini.'
                                        : 'Belum ada tugas tambahan pada kategori ini.',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredTasks.length,
                          itemBuilder: (ctx, index) {
                            final isLast = index == filteredTasks.length - 1;
                            return _buildTaskTimelineItem(filteredTasks[index], isLast);
                          },
                        ),
                    ],
                  ),
                ),
    );
  }

  // Header Banner Sederhana & Status Tahun Ajaran
  Widget _buildHeaderBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A8A).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.school, color: Color(0xFF1E3A8A), size: 20),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SMK SAS - Sistem Penugasan Resmi & Alur Kerja Sekuensial',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                ),
                Text(
                  'Tugas terbuka berurutan • Bukti fisik wajib foto/video • Validasi pimpinan membuka tugas berikutnya',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: () => setState(() => _showKpiSummary = !_showKpiSummary),
            icon: Icon(_showKpiSummary ? Icons.visibility_off : Icons.bar_chart, size: 16),
            label: Text(_showKpiSummary ? 'Tutup KPI' : 'Lihat KPI', style: const TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }

  // Tab View Filter Mode (SEMUA, BUTUH_VALIDASI, AKTIF, DISETUJUI)
  Widget _buildFilterModeTabs(int total, int pending, int approved) {
    return Row(
      children: [
        _buildModeTab('SEMUA', 'Semua Jobdesk ($total)', Icons.view_list_rounded, Colors.blue),
        const SizedBox(width: 8),
        _buildModeTab(
          'BUTUH_VALIDASI',
          '🔔 Butuh Validasi ($pending)',
          Icons.pending_actions_rounded,
          pending > 0 ? Colors.amber.shade900 : Colors.grey,
          isHighlight: pending > 0,
        ),
        const SizedBox(width: 8),
        _buildModeTab('AKTIF', '⚡ Sedang Aktif', Icons.play_arrow_rounded, Colors.green),
        const SizedBox(width: 8),
        _buildModeTab('DISETUJUI', '✅ Tuntas ($approved)', Icons.check_circle_outline, const Color(0xFF107C41)),
      ],
    );
  }

  Widget _buildModeTab(String key, String label, IconData icon, Color color, {bool isHighlight = false}) {
    final isSelected = _filterMode == key;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _filterMode = key);
          _loadData();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF0F172A) : (isHighlight ? Colors.amber.shade100 : Colors.white),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? const Color(0xFF0F172A) : (isHighlight ? Colors.amber.shade400 : Colors.grey.shade300),
              width: isHighlight ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected || isHighlight ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : (isHighlight ? Colors.amber.shade900 : const Color(0xFF334155)),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Horizontal Role Category Bar
  Widget _buildRoleFilterTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _roleTabs.map((tab) {
          final isSelected = _selectedRole == tab['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              avatar: Icon(tab['icon'] as IconData, size: 15, color: isSelected ? Colors.white : Colors.grey.shade700),
              label: Text(tab['label']!),
              selected: isSelected,
              selectedColor: const Color(0xFF1E3A8A),
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF334155),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: isSelected ? const Color(0xFF1E3A8A) : Colors.grey.shade300),
              ),
              onSelected: (val) {
                if (val) {
                  setState(() => _selectedRole = tab['key']!);
                  _loadData();
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  // Header Metrik KPI & Akumulasi 1 Tahun
  Widget _buildKpiHeaderCard() {
    final int kpiPercent = _summary?['kpiPercent'] ?? 0;
    final double avgScore = (_summary?['averageScore'] ?? 0.0).toDouble();
    final String predikat = _summary?['predikatKinerja'] ?? 'Cukup';
    final String insentif = _summary?['statusInsentifBonus'] ?? '-';
    final String raporMutu = _summary?['kontribusiRaporMutu'] ?? '-';

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.workspace_premium, color: Color(0xFFFBBF24), size: 22),
                  SizedBox(width: 8),
                  Text(
                    'Akumulasi Capaian KPI & Evaluasi Kinerja Tahunan',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBBF24).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFBBF24).withOpacity(0.3)),
                ),
                child: const Text(
                  'Tahun Ajaran 2026/2027',
                  style: TextStyle(color: Color(0xFFFBBF24), fontWeight: FontWeight.bold, fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              // Radial / Percentage Circle
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF107C41), width: 3),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$kpiPercent%',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
                      ),
                      const Text('Capaian KPI', style: TextStyle(color: Colors.white70, fontSize: 9)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Summary Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildStatChip('Disetujui', '${_summary?['disetujui'] ?? 0} Tugas', Colors.green),
                        const SizedBox(width: 6),
                        _buildStatChip('Review', '${_summary?['menungguValidasi'] ?? 0}', Colors.amber),
                        const SizedBox(width: 6),
                        _buildStatChip('Terkunci', '${_summary?['terkunci'] ?? 0}', Colors.grey),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Predikat: $predikat (Rata-rata Skor: $avgScore)',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Insentif: $insentif',
                      style: const TextStyle(color: Color(0xFF34D399), fontSize: 10, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      'Rapor Mutu: $raporMutu',
                      style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String title, String val, MaterialColor color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$title: ', style: TextStyle(color: color.shade200, fontSize: 10)),
          Text(val, style: TextStyle(color: color.shade100, fontWeight: FontWeight.bold, fontSize: 10)),
        ],
      ),
    );
  }

  // Item Timeline Stepper Terpadu
  Widget _buildTaskTimelineItem(dynamic task, bool isLast) {
    final int urutan = task['urutan'] ?? 1;
    final String status = task['status'] ?? 'TERKUNCI';
    final double bobot = (task['bobotKpi'] ?? 10.0).toDouble();

    Color statusColor;
    IconData statusIcon;
    String statusLabel;

    switch (status) {
      case 'DISETUJUI':
        statusColor = const Color(0xFF107C41);
        statusIcon = Icons.check_circle_rounded;
        statusLabel = 'TUNTAS & DISETUJUI';
        break;
      case 'MENUNGGU_VALIDASI':
        statusColor = const Color(0xFFD97706);
        statusIcon = Icons.hourglass_top_rounded;
        statusLabel = 'MENUNGGU VALIDASI KEPSEK';
        break;
      case 'SEDANG_DIKERJAKAN':
        statusColor = const Color(0xFF2563EB);
        statusIcon = Icons.play_circle_fill_rounded;
        statusLabel = 'SEDANG BERJALAN';
        break;
      case 'PERLU_REVISI':
        statusColor = const Color(0xFFDC2626);
        statusIcon = Icons.error_outline_rounded;
        statusLabel = 'PERLU REVISI';
        break;
      case 'TERBUKA':
        statusColor = const Color(0xFF059669);
        statusIcon = Icons.lock_open_rounded;
        statusLabel = 'SIAP DIKERJAKAN';
        break;
      default:
        statusColor = Colors.grey.shade500;
        statusIcon = Icons.lock_outline_rounded;
        statusLabel = 'TERKUNCI';
    }

    final bool isExecutable = status == 'TERBUKA' || status == 'SEDANG_DIKERJAKAN' || status == 'PERLU_REVISI';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Kolom Kiri: Indikator Stepper Timeline
        Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(color: statusColor, width: 2),
              ),
              child: Center(
                child: Text(
                  '#$urutan',
                  style: TextStyle(fontWeight: FontWeight.bold, color: statusColor, fontSize: 13),
                ),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 140,
                color: status == 'DISETUJUI' ? const Color(0xFF107C41).withOpacity(0.5) : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 14),

        // Kolom Kanan: Card Konten Tugas
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Card(
              elevation: isExecutable ? 2 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isExecutable
                      ? (status == 'SEDANG_DIKERJAKAN' ? const Color(0xFF2563EB) : const Color(0xFF107C41).withOpacity(0.3))
                      : (status == 'MENUNGGU_VALIDASI' ? Colors.amber.shade300 : Colors.grey.shade200),
                  width: status == 'SEDANG_DIKERJAKAN' || status == 'MENUNGGU_VALIDASI' ? 2 : 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row Header: Role, Target Guru, Bobot, Status
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            task['roleJabatan'] ?? 'WAKA',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Color(0xFF0F172A)),
                          ),
                        ),
                        const SizedBox(width: 6),

                        // Info Penugasan Spesifik GTK jika ada
                        if (task['gtk'] != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.purple.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.person, size: 12, color: Colors.purple),
                                const SizedBox(width: 4),
                                Text(
                                  task['gtk']['namaLengkap'] ?? 'Guru',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.purple),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Bobot: ${bobot.toInt()}%',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.blue),
                          ),
                        ),
                        const Spacer(),

                        // Status Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: statusColor.withOpacity(0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, color: statusColor, size: 13),
                              const SizedBox(width: 5),
                              Text(
                                statusLabel,
                                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Judul Tugas
                    Text(
                      task['judulTugas'] ?? '-',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: status == 'TERKUNCI' ? Colors.grey.shade600 : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Deskripsi
                    Text(
                      task['deskripsi'] ?? '-',
                      style: TextStyle(
                        fontSize: 12,
                        color: status == 'TERKUNCI' ? Colors.grey : const Color(0xFF475569),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Target Luaran
                    if (task['targetOutput'] != null && task['targetOutput'].toString().isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.flag_outlined, size: 14, color: Color(0xFF1E3A8A)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Target Luaran: ${task['targetOutput']}',
                                style: const TextStyle(fontSize: 11, color: Color(0xFF1E3A8A), fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Status Laporan & Validasi
                    if (status == 'DISETUJUI' || status == 'MENUNGGU_VALIDASI' || status == 'PERLU_REVISI') ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: status == 'DISETUJUI' ? Colors.green.shade50 : (status == 'PERLU_REVISI' ? Colors.red.shade50 : Colors.amber.shade50),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: status == 'DISETUJUI' ? Colors.green.shade200 : (status == 'PERLU_REVISI' ? Colors.red.shade200 : Colors.amber.shade200),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  status == 'DISETUJUI' ? Icons.check_circle : (status == 'PERLU_REVISI' ? Icons.error : Icons.pending),
                                  size: 16,
                                  color: status == 'DISETUJUI' ? const Color(0xFF107C41) : (status == 'PERLU_REVISI' ? Colors.red : Colors.amber.shade800),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  status == 'DISETUJUI'
                                      ? 'Tervalidasi oleh Kepala Sekolah (Skor: ${task['nilaiSkor']?.toInt() ?? 95}/100)'
                                      : (status == 'PERLU_REVISI' ? 'Catatan Perbaikan dari Kepala Sekolah:' : 'Bukti Fisik Telah Diserahkan & Menunggu Review:'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: status == 'DISETUJUI' ? const Color(0xFF107C41) : (status == 'PERLU_REVISI' ? Colors.red.shade900 : Colors.amber.shade900),
                                  ),
                                ),
                              ],
                            ),
                            if (task['catatanValidasi'] != null && task['catatanValidasi'].toString().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(task['catatanValidasi'], style: const TextStyle(fontSize: 11, color: Colors.black87)),
                            ],
                            if (task['buktiFisikUrl'] != null && task['buktiFisikUrl'].toString().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.attachment, size: 14, color: Color(0xFF107C41)),
                                  const SizedBox(width: 4),
                                  Text('Berkas: ${task['namaFileBukti'] ?? task['buktiFisikUrl']}', style: const TextStyle(fontSize: 10, color: Color(0xFF107C41))),
                                ],
                              ),
                            ],
                            if (task['buktiFisikVideoLink'] != null && task['buktiFisikVideoLink'].toString().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.video_library, size: 14, color: Colors.red),
                                  const SizedBox(width: 4),
                                  Text('Video: ${task['buktiFisikVideoLink']}', style: const TextStyle(fontSize: 10, color: Colors.blue)),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Action Buttons Bar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (status == 'TERKUNCI')
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(6)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.lock_clock, size: 13, color: Colors.grey),
                                const SizedBox(width: 6),
                                Text(
                                  'Selesaikan tugas #${urutan - 1} untuk membuka tugas ini',
                                  style: const TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
                                ),
                              ],
                            ),
                          ),

                        if (status == 'TERBUKA')
                          ElevatedButton.icon(
                            onPressed: () => _handleMulaiTugas(task),
                            icon: const Icon(Icons.play_arrow, size: 16),
                            label: const Text('Mulai Kerjakan Tugas Ini', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),

                        if (status == 'SEDANG_DIKERJAKAN' || status == 'PERLU_REVISI')
                          ElevatedButton.icon(
                            onPressed: () => _showSubmitDialog(task),
                            icon: const Icon(Icons.upload_file, size: 16),
                            label: const Text('Laporkan & Unggah Bukti', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF107C41),
                              foregroundColor: Colors.white,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),

                        if (status == 'MENUNGGU_VALIDASI') ...[
                          OutlinedButton.icon(
                            onPressed: () => _showSubmitDialog(task),
                            icon: const Icon(Icons.edit, size: 14),
                            label: const Text('Perbarui Bukti', style: TextStyle(fontSize: 11)),
                            style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () => _showValidasiDialog(task),
                            icon: const Icon(Icons.verified, size: 16),
                            label: const Text('Validasi (Kepala Sekolah)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0F172A),
                              foregroundColor: Colors.white,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
