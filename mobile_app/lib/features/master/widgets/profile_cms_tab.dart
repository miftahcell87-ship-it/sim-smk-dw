import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/image_provider_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/animated_smk_mascot.dart';

class ProfileCmsTab extends ConsumerStatefulWidget {
  const ProfileCmsTab({super.key});

  @override
  ConsumerState<ProfileCmsTab> createState() => _ProfileCmsTabState();
}

class _ProfileCmsTabState extends ConsumerState<ProfileCmsTab> {
  bool _isLoadingProfileCms = false;
  bool _isSavingProfileCms = false;
  bool _isUploadingKepsekFoto = false;
  Uint8List? _uploadedKepsekFotoBytes;

  // Profile CMS Controllers (Web smkdw.id & PPDB Online)
  late TextEditingController _profilNamaSekolahCtrl;
  late TextEditingController _profilYayasanCtrl;
  late TextEditingController _profilNpsnCtrl;
  late TextEditingController _profilAkreditasiCtrl;
  late TextEditingController _profilTaglineCtrl;
  late TextEditingController _profilAlamatCtrl;
  late TextEditingController _profilTeleponCtrl;
  late TextEditingController _profilEmailCtrl;
  late TextEditingController _profilWaPpdbCtrl;
  late TextEditingController _profilJamLayananCtrl;
  late TextEditingController _profilMapsCtrl;

  late TextEditingController _profilKepsekNamaCtrl;
  late TextEditingController _profilKepsekNipCtrl;
  late TextEditingController _profilKepsekJabatanCtrl;
  late TextEditingController _profilKepsekFotoUrlCtrl;
  late TextEditingController _profilKepsekJudulCtrl;
  late TextEditingController _profilKepsekSambutanCtrl;

  bool _profilPpdbStatusVal = true;
  late TextEditingController _profilPpdbTahunAjaranCtrl;
  late TextEditingController _profilPpdbGelombangCtrl;
  late TextEditingController _profilPpdbBiayaCtrl;
  late TextEditingController _profilPpdbUangGedungCtrl;
  late TextEditingController _profilPpdbKuotaCtrl;
  late TextEditingController _profilPpdbCatatanCtrl;
  late TextEditingController _profilPpdbBrosurCtrl;
  late TextEditingController _profilPpdbApkCtrl;

  late TextEditingController _profilFasil1TitleCtrl;
  late TextEditingController _profilFasil1DescCtrl;
  late TextEditingController _profilFasil2TitleCtrl;
  late TextEditingController _profilFasil2DescCtrl;
  late TextEditingController _profilFasil3TitleCtrl;
  late TextEditingController _profilFasil3DescCtrl;
  late TextEditingController _profilFasil4TitleCtrl;
  late TextEditingController _profilFasil4DescCtrl;

  late TextEditingController _profilTsmSubCtrl;
  late TextEditingController _profilTsmDescCtrl;
  late TextEditingController _profilTsmProspekCtrl;
  late TextEditingController _profilTkjSubCtrl;
  late TextEditingController _profilTkjDescCtrl;
  late TextEditingController _profilTkjProspekCtrl;
  late TextEditingController _profilVisiCtrl;
  late TextEditingController _profilMisiCtrl;

  @override
  void initState() {
    super.initState();
    _initProfileCmsControllers();
  }

  void _initProfileCmsControllers() {
    _profilNamaSekolahCtrl = TextEditingController(text: 'SMKS Dharma Wanita Kromengan');
    _profilYayasanCtrl = TextEditingController(text: 'YPLP PGRI / Yayasan Dharma Wanita');
    _profilNpsnCtrl = TextEditingController(text: '20517748');
    _profilAkreditasiCtrl = TextEditingController(text: 'B');
    _profilTaglineCtrl = TextEditingController(text: 'Sekolah Vokasi Berkarakter, Unggul & Siap Kerja (BMW)');
    _profilAlamatCtrl = TextEditingController(text: 'Jl. Nailun Selatan No. 22, Kromengan, Malang');
    _profilTeleponCtrl = TextEditingController(text: '(0341) 385555');
    _profilEmailCtrl = TextEditingController(text: 'smk.kromengan0735@gmail.com');
    _profilWaPpdbCtrl = TextEditingController(text: '6285700000000');
    _profilJamLayananCtrl = TextEditingController(text: 'Senin - Sabtu: 07:00 - 15:00 WIB');
    _profilMapsCtrl = TextEditingController(text: 'https://maps.google.com/maps?q=SMK+Dharma+Wanita+Kromengan+Malang&t=&z=15&ie=UTF8&iwloc=&output=embed');

    _profilKepsekNamaCtrl = TextEditingController(text: 'Drs. H. Mulyono, M.Pd.');
    _profilKepsekNipCtrl = TextEditingController(text: '197508122000031001');
    _profilKepsekJabatanCtrl = TextEditingController(text: 'Kepala SMKS Dharma Wanita Kromengan');
    _profilKepsekFotoUrlCtrl = TextEditingController(text: '/school_assets/kepala_sekolah.jpg');
    _profilKepsekJudulCtrl = TextEditingController(text: 'Membangun Kompetensi Kejuruan dengan Karakter Kuat, Disiplin, dan Adaptasi Teknologi Terkini');
    _profilKepsekSambutanCtrl = TextEditingController(text: 'Assalamu’alaikum Warahmatullahi Wabarakatuh,\n\nPuji syukur ke hadirat Allah SWT atas peluncuran portal terpadu dan PPDB Online SMKS Dharma Wanita Kromengan tahun ajaran 2026/2027. Sekolah kami berkomitmen menjadi wadah pembinaan generasi muda yang berakhlak mulia, kompeten di bidang vokasi, serta berdaya saing tinggi.\n\nMelalui program keahlian unggulan Teknik Sepeda Motor (Standar Astra Honda AHASS) dan Teknik Komputer & Jaringan (Mikrotik Academy), kami memastikan setiap siswa memperoleh keahlian praktis yang langsung dibutuhkan dunia industri.\n\nWassalamu’alaikum Warahmatullahi Wabarakatuh.');

    _profilPpdbStatusVal = true;
    _profilPpdbTahunAjaranCtrl = TextEditingController(text: '2026/2027');
    _profilPpdbGelombangCtrl = TextEditingController(text: 'Gelombang 1 (Reguler & Beasiswa)');
    _profilPpdbBiayaCtrl = TextEditingController(text: 'Gratis (Bebas Biaya Formulir)');
    _profilPpdbUangGedungCtrl = TextEditingController(text: 'Bebas Uang Gedung 100%');
    _profilPpdbKuotaCtrl = TextEditingController(text: '120');
    _profilPpdbCatatanCtrl = TextEditingController(text: 'Dapatkan seragam praktik gratis untuk 50 pendaftar pertama!');
    _profilPpdbBrosurCtrl = TextEditingController(text: '/uploads/brosur_ppdb_2026.pdf');
    _profilPpdbApkCtrl = TextEditingController(text: '/download/DW_REV_4_0.apk');

    _profilFasil1TitleCtrl = TextEditingController(text: 'Bebas Uang Gedung');
    _profilFasil1DescCtrl = TextEditingController(text: 'Bebas pungutan sumbangan pembangunan gedung bagi seluruh pendaftar.');
    _profilFasil2TitleCtrl = TextEditingController(text: 'Beasiswa Prestasi');
    _profilFasil2DescCtrl = TextEditingController(text: 'Tersedia beasiswa rapor, tahfidz Qur’an, dan beasiswa kurang mampu.');
    _profilFasil3TitleCtrl = TextEditingController(text: 'Bursa Kerja Khusus');
    _profilFasil3DescCtrl = TextEditingController(text: 'Penyaluran langsung kerja ke 15+ mitra DU/DI ternama Jawa Timur.');
    _profilFasil4TitleCtrl = TextEditingController(text: 'Free Akses Hotspot');
    _profilFasil4DescCtrl = TextEditingController(text: 'Lab komputer full AC, internet gigabit, dan bengkel praktik motor lengkap.');

    _profilTsmSubCtrl = TextEditingController(text: 'Standar Astra Honda (AHASS)');
    _profilTsmDescCtrl = TextEditingController(text: 'Mencetak mekanik andal dan teknisi injeksi modern dengan sertifikasi industri. Langsung terserap di jaringan AHASS & memiliki teaching factory bengkel resmi.');
    _profilTsmProspekCtrl = TextEditingController(text: 'Mekanik Sepeda Motor, Service Advisor, Modifikator, Wirausaha Bengkel Motor Mandiri.');
    _profilTkjSubCtrl = TextEditingController(text: 'Mikrotik Academy & Fiber Optic');
    _profilTkjDescCtrl = TextEditingController(text: 'Menguasai perakitan komputer, instalasi Linux/Windows, konfigurasi Routerboard Mikrotik, jaringan kabel Fiber Optic, dan administrasi server cloud.');
    _profilTkjProspekCtrl = TextEditingController(text: 'Network Administrator, Teknisi ISP / Fiber Optic, IT Support Officer, Freelance Web Engineer.');
    _profilVisiCtrl = TextEditingController(text: 'Terwujudnya Lembaga Pendidikan Menengah Kejuruan yang Unggul, Berkarakter Religius, Adaptif terhadap Kemajuan IPTEK, dan Menghasilkan Lulusan yang Mandiri serta Terserap di Dunia Industri.');
    _profilMisiCtrl = TextEditingController(text: 'Menyelenggarakan pendidikan kejuruan yang berlandaskan iman dan taqwa kepada Tuhan Yang Maha Esa.\nMengembangkan kurikulum berbasis industri yang selaras dengan kebutuhan dunia usaha dan dunia kerja (DUDI).\nMenyediakan sarana dan prasarana laboratorium serta bengkel standar industri modern.\nMembekali peserta didik dengan jiwa kewirausahaan (entrepreneurship) yang tangguh dan mandiri.');

    _loadSchoolProfileFromApi();
  }

  Future<void> _loadSchoolProfileFromApi() async {
    try {
      setState(() => _isLoadingProfileCms = true);
      final client = ref.read(apiClientProvider);
      final res = await client.get('/sekolah/profile');
      if (res.data != null && res.data['data'] != null) {
        final d = res.data['data'] as Map<String, dynamic>;
        if (mounted) {
          setState(() {
            if (d['namaSekolah'] != null) _profilNamaSekolahCtrl.text = d['namaSekolah'];
            if (d['yayasan'] != null) _profilYayasanCtrl.text = d['yayasan'];
            if (d['npsn'] != null) _profilNpsnCtrl.text = d['npsn'];
            if (d['akreditasi'] != null) _profilAkreditasiCtrl.text = d['akreditasi'];
            if (d['tagline'] != null) _profilTaglineCtrl.text = d['tagline'];
            if (d['alamat'] != null) _profilAlamatCtrl.text = d['alamat'];
            if (d['telepon'] != null) _profilTeleponCtrl.text = d['telepon'];
            if (d['email'] != null) _profilEmailCtrl.text = d['email'];
            if (d['whatsappPpdb'] != null) _profilWaPpdbCtrl.text = d['whatsappPpdb'];
            if (d['jamPelayanan'] != null) _profilJamLayananCtrl.text = d['jamPelayanan'];
            if (d['mapsEmbedUrl'] != null) _profilMapsCtrl.text = d['mapsEmbedUrl'];
            if (d['visi'] != null) _profilVisiCtrl.text = d['visi'].toString();
            if (d['misi'] is List) {
              _profilMisiCtrl.text = (d['misi'] as List).map((e) => e.toString()).join('\n');
            }

            final kepsek = d['kepsek'] as Map<String, dynamic>?;
            if (kepsek != null) {
              if (kepsek['nama'] != null) _profilKepsekNamaCtrl.text = kepsek['nama'];
              if (kepsek['nip'] != null) _profilKepsekNipCtrl.text = kepsek['nip'];
              if (kepsek['jabatan'] != null) _profilKepsekJabatanCtrl.text = kepsek['jabatan'];
              if (kepsek['foto'] != null) _profilKepsekFotoUrlCtrl.text = kepsek['foto'];
              if (kepsek['judulSambutan'] != null) _profilKepsekJudulCtrl.text = kepsek['judulSambutan'];
              if (kepsek['isiSambutan'] != null) _profilKepsekSambutanCtrl.text = kepsek['isiSambutan'];
            }

            final ppdb = d['ppdb'] as Map<String, dynamic>?;
            if (ppdb != null) {
              _profilPpdbStatusVal = ppdb['status'] == 'BUKA';
              if (ppdb['tahunAjaran'] != null) _profilPpdbTahunAjaranCtrl.text = ppdb['tahunAjaran'];
              if (ppdb['gelombang'] != null) _profilPpdbGelombangCtrl.text = ppdb['gelombang'];
              if (ppdb['biayaPendaftaran'] != null) _profilPpdbBiayaCtrl.text = ppdb['biayaPendaftaran'];
              if (ppdb['uangGedung'] != null) _profilPpdbUangGedungCtrl.text = ppdb['uangGedung'];
              if (ppdb['kuota'] != null) _profilPpdbKuotaCtrl.text = ppdb['kuota'].toString();
              if (ppdb['catatan'] != null) _profilPpdbCatatanCtrl.text = ppdb['catatan'];
              if (ppdb['linkBrosur'] != null) _profilPpdbBrosurCtrl.text = ppdb['linkBrosur'];
              if (ppdb['linkApk'] != null) _profilPpdbApkCtrl.text = ppdb['linkApk'];
            }

            final fasil = d['fasilitas'] as List?;
            if (fasil != null) {
              if (fasil.isNotEmpty) {
                _profilFasil1TitleCtrl.text = fasil[0]['title'] ?? '';
                _profilFasil1DescCtrl.text = fasil[0]['desc'] ?? '';
              }
              if (fasil.length > 1) {
                _profilFasil2TitleCtrl.text = fasil[1]['title'] ?? '';
                _profilFasil2DescCtrl.text = fasil[1]['desc'] ?? '';
              }
              if (fasil.length > 2) {
                _profilFasil3TitleCtrl.text = fasil[2]['title'] ?? '';
                _profilFasil3DescCtrl.text = fasil[2]['desc'] ?? '';
              }
              if (fasil.length > 3) {
                _profilFasil4TitleCtrl.text = fasil[3]['title'] ?? '';
                _profilFasil4DescCtrl.text = fasil[3]['desc'] ?? '';
              }
            }

            final jur = d['jurusan'] as List?;
            if (jur != null) {
              final tsm = jur.firstWhere((j) => j['kode'] == 'TSM', orElse: () => null);
              if (tsm != null) {
                if (tsm['sub'] != null) _profilTsmSubCtrl.text = tsm['sub'];
                if (tsm['deskripsi'] != null) _profilTsmDescCtrl.text = tsm['deskripsi'];
                if (tsm['prospek'] != null) _profilTsmProspekCtrl.text = tsm['prospek'];
              }
              final tkj = jur.firstWhere((j) => j['kode'] == 'TKJ', orElse: () => null);
              if (tkj != null) {
                if (tkj['sub'] != null) _profilTkjSubCtrl.text = tkj['sub'];
                if (tkj['deskripsi'] != null) _profilTkjDescCtrl.text = tkj['deskripsi'];
                if (tkj['prospek'] != null) _profilTkjProspekCtrl.text = tkj['prospek'];
              }
            }
          });
        }
      }
    } catch (err) {
      debugPrint('Error load profil cms: $err');
    } finally {
      if (mounted) setState(() => _isLoadingProfileCms = false);
    }
  }

  Future<void> _pickAndUploadKepsekFoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked == null) return;

      if (!mounted) return;
      setState(() => _isUploadingKepsekFoto = true);
      final bytes = await picked.readAsBytes();
      final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';

      String? serverUrl;
      try {
        final res = await ApiClient.dio.post('/upload', data: {
          'base64': base64Str,
          'filename': 'kepsek_${DateTime.now().millisecondsSinceEpoch}_${picked.name}',
        });
        if (res.data != null && res.data['url'] != null) {
          serverUrl = res.data['url'];
        }
      } catch (err) {
        debugPrint('Upload foto kepsek error: $err');
      }

      final finalUrl = serverUrl ?? base64Str;
      if (mounted) {
        setState(() {
          _uploadedKepsekFotoBytes = bytes;
          _profilKepsekFotoUrlCtrl.text = finalUrl;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto Kepala Sekolah berhasil dipilih & diunggah!'),
            backgroundColor: Color(0xFF0284C7),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error pick foto kepsek: $e');
    } finally {
      if (mounted) setState(() => _isUploadingKepsekFoto = false);
    }
  }

  Future<void> _saveSchoolProfileToApi() async {
    try {
      setState(() => _isSavingProfileCms = true);
      final client = ref.read(apiClientProvider);

      final payload = {
        'namaSekolah': _profilNamaSekolahCtrl.text.trim(),
        'yayasan': _profilYayasanCtrl.text.trim(),
        'npsn': _profilNpsnCtrl.text.trim(),
        'akreditasi': _profilAkreditasiCtrl.text.trim(),
        'tagline': _profilTaglineCtrl.text.trim(),
        'alamat': _profilAlamatCtrl.text.trim(),
        'telepon': _profilTeleponCtrl.text.trim(),
        'email': _profilEmailCtrl.text.trim(),
        'whatsappPpdb': _profilWaPpdbCtrl.text.trim(),
        'jamPelayanan': _profilJamLayananCtrl.text.trim(),
        'mapsEmbedUrl': _profilMapsCtrl.text.trim(),
        'visi': _profilVisiCtrl.text.trim(),
        'misi': _profilMisiCtrl.text
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),

        'kepsek': {
          'nama': _profilKepsekNamaCtrl.text.trim(),
          'nip': _profilKepsekNipCtrl.text.trim(),
          'jabatan': _profilKepsekJabatanCtrl.text.trim(),
          'foto': _profilKepsekFotoUrlCtrl.text.trim(),
          'judulSambutan': _profilKepsekJudulCtrl.text.trim(),
          'isiSambutan': _profilKepsekSambutanCtrl.text.trim(),
        },

        'ppdb': {
          'status': _profilPpdbStatusVal ? 'BUKA' : 'TUTUP',
          'tahunAjaran': _profilPpdbTahunAjaranCtrl.text.trim(),
          'gelombang': _profilPpdbGelombangCtrl.text.trim(),
          'biayaPendaftaran': _profilPpdbBiayaCtrl.text.trim(),
          'uangGedung': _profilPpdbUangGedungCtrl.text.trim(),
          'kuota': int.tryParse(_profilPpdbKuotaCtrl.text.trim()) ?? 120,
          'linkBrosur': _profilPpdbBrosurCtrl.text.trim(),
          'linkApk': _profilPpdbApkCtrl.text.trim(),
          'catatan': _profilPpdbCatatanCtrl.text.trim(),
        },

        'fasilitas': [
          {'title': _profilFasil1TitleCtrl.text.trim(), 'desc': _profilFasil1DescCtrl.text.trim()},
          {'title': _profilFasil2TitleCtrl.text.trim(), 'desc': _profilFasil2DescCtrl.text.trim()},
          {'title': _profilFasil3TitleCtrl.text.trim(), 'desc': _profilFasil3DescCtrl.text.trim()},
          {'title': _profilFasil4TitleCtrl.text.trim(), 'desc': _profilFasil4DescCtrl.text.trim()},
        ],

        'jurusan': [
          {
            'kode': 'TSM',
            'nama': 'Teknik Sepeda Motor',
            'sub': _profilTsmSubCtrl.text.trim(),
            'deskripsi': _profilTsmDescCtrl.text.trim(),
            'prospek': _profilTsmProspekCtrl.text.trim(),
            'fasilitas': 'Bengkel Praktik Standar Astra, Scanner Injeksi Honda, SST Lengkap',
          },
          {
            'kode': 'TKJ',
            'nama': 'Teknik Komputer & Jaringan',
            'sub': _profilTkjSubCtrl.text.trim(),
            'deskripsi': _profilTkjDescCtrl.text.trim(),
            'prospek': _profilTkjProspekCtrl.text.trim(),
            'fasilitas': 'Lab Komputer AC, Routerboard Mikrotik per Siswa, Splicer Fiber Optic, Server Cloud',
          },
        ]
      };

      final res = await client.post('/sekolah/profile', data: payload);
      if (res.data != null && res.data['success'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Sukses! Seluruh konten Profil Sekolah publik smkdw.id, Sambutan Kepsek, & PPDB Online berhasil diperbarui dan disinkronkan.',
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF047857),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan profil: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSavingProfileCms = false);
    }
  }

  @override
  void dispose() {
    _profilNamaSekolahCtrl.dispose();
    _profilYayasanCtrl.dispose();
    _profilNpsnCtrl.dispose();
    _profilAkreditasiCtrl.dispose();
    _profilTaglineCtrl.dispose();
    _profilAlamatCtrl.dispose();
    _profilTeleponCtrl.dispose();
    _profilEmailCtrl.dispose();
    _profilWaPpdbCtrl.dispose();
    _profilJamLayananCtrl.dispose();
    _profilMapsCtrl.dispose();

    _profilKepsekNamaCtrl.dispose();
    _profilKepsekNipCtrl.dispose();
    _profilKepsekJabatanCtrl.dispose();
    _profilKepsekFotoUrlCtrl.dispose();
    _profilKepsekJudulCtrl.dispose();
    _profilKepsekSambutanCtrl.dispose();

    _profilPpdbTahunAjaranCtrl.dispose();
    _profilPpdbGelombangCtrl.dispose();
    _profilPpdbBiayaCtrl.dispose();
    _profilPpdbUangGedungCtrl.dispose();
    _profilPpdbKuotaCtrl.dispose();
    _profilPpdbCatatanCtrl.dispose();
    _profilPpdbBrosurCtrl.dispose();
    _profilPpdbApkCtrl.dispose();

    _profilFasil1TitleCtrl.dispose();
    _profilFasil1DescCtrl.dispose();
    _profilFasil2TitleCtrl.dispose();
    _profilFasil2DescCtrl.dispose();
    _profilFasil3TitleCtrl.dispose();
    _profilFasil3DescCtrl.dispose();
    _profilFasil4TitleCtrl.dispose();
    _profilFasil4DescCtrl.dispose();

    _profilTsmSubCtrl.dispose();
    _profilTsmDescCtrl.dispose();
    _profilTsmProspekCtrl.dispose();
    _profilTkjSubCtrl.dispose();
    _profilTkjDescCtrl.dispose();
    _profilTkjProspekCtrl.dispose();
    _profilVisiCtrl.dispose();
    _profilMisiCtrl.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ResponsiveContainer(
        maxWidth: 1100,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const AnimatedSmkMascotBanner(
              title: 'PENGATURAN PROFIL RESMI smkdw.id & PPDB ONLINE 🌐',
              subtitle: 'Kelola seluruh konten profil publik website smkdw.id, foto & sambutan kepala sekolah, banner PPDB, kejuruan TSM & TKJ, fasilitas khusus siswa, serta kontak layanan.',
            ),
            const SizedBox(height: 14),

            // Top Toolbar Action
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _profilPpdbStatusVal ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _profilPpdbStatusVal ? const Color(0xFF86EFAC) : const Color(0xFFFCA5A5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _profilPpdbStatusVal ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _profilPpdbStatusVal ? 'PPDB DIBUKA (Aktif Online)' : 'PPDB DITUTUP (Offline)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _profilPpdbStatusVal ? const Color(0xFF166534) : const Color(0xFF991B1B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_isLoadingProfileCms) ...[
                          const SizedBox(width: 10),
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 6),
                          const Text('Memuat...', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            final uri = Uri.parse('https://smkdw.id');
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          },
                          icon: const Icon(Icons.open_in_new, size: 16, color: Color(0xFF0284C7)),
                          label: const Text('Buka Website smkdw.id', style: TextStyle(color: Color(0xFF0284C7), fontSize: 12)),
                        ),
                        OutlinedButton.icon(
                          onPressed: _loadSchoolProfileFromApi,
                          icon: const Icon(Icons.refresh, size: 16),
                          label: const Text('Muat Ulang', style: TextStyle(fontSize: 12)),
                        ),
                        ElevatedButton.icon(
                          onPressed: _isSavingProfileCms ? null : _saveSchoolProfileToApi,
                          icon: _isSavingProfileCms
                              ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.save, size: 16, color: Colors.white),
                          label: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF047857)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Card 1: Identitas & Lembaga Sekolah
            _buildProfileSectionCard(
              title: '1. Identitas Sekolah & Lembaga',
              icon: Icons.account_balance_outlined,
              iconColor: const Color(0xFF0284C7),
              children: [
                _buildProfileTextField('Nama Resmi Sekolah', _profilNamaSekolahCtrl, hint: 'SMKS Dharma Wanita Kromengan'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildProfileTextField('Yayasan Penyelenggara', _profilYayasanCtrl, hint: 'YPLP PGRI / Dharma Wanita')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildProfileTextField('NPSN', _profilNpsnCtrl, hint: '20517748')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildProfileTextField('Akreditasi', _profilAkreditasiCtrl, hint: 'B')),
                  ],
                ),
                const SizedBox(height: 12),
                _buildProfileTextField('Tagline / Slogan Sekolah', _profilTaglineCtrl, hint: 'Sekolah Vokasi Berkarakter, Unggul & Siap Kerja (BMW)'),
              ],
            ),
            const SizedBox(height: 16),

            // Card 2: Kepala Sekolah & Pidato Sambutan
            _buildProfileSectionCard(
              title: '2. Foto Asli & Sambutan Kepala Sekolah',
              icon: Icons.person_pin_outlined,
              iconColor: const Color(0xFF7C3AED),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Preview Foto Kepsek
                    Column(
                      children: [
                        Container(
                          width: 110,
                          height: 135,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.4), width: 2),
                            image: _uploadedKepsekFotoBytes != null
                                ? DecorationImage(image: MemoryImage(_uploadedKepsekFotoBytes!), fit: BoxFit.cover)
                                : (_profilKepsekFotoUrlCtrl.text.isNotEmpty
                                    ? DecorationImage(
                                        image: resolveImageProvider(_profilKepsekFotoUrlCtrl.text) ??
                                            const NetworkImage('/school_assets/kepala_sekolah.jpg'),
                                        fit: BoxFit.cover,
                                      )
                                    : null),
                          ),
                          child: (_uploadedKepsekFotoBytes == null && _profilKepsekFotoUrlCtrl.text.isEmpty)
                              ? const Icon(Icons.person, size: 50, color: Colors.grey)
                              : null,
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _isUploadingKepsekFoto ? null : _pickAndUploadKepsekFoto,
                          icon: _isUploadingKepsekFoto
                              ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.photo_camera, size: 14),
                          label: const Text('Ganti Foto', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: _buildProfileTextField('Nama Lengkap & Gelar', _profilKepsekNamaCtrl, hint: 'Drs. H. Mulyono, M.Pd.')),
                              const SizedBox(width: 12),
                              Expanded(child: _buildProfileTextField('NIP Kepala Sekolah', _profilKepsekNipCtrl, hint: '197508122000031001')),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: _buildProfileTextField('Jabatan Resmi', _profilKepsekJabatanCtrl, hint: 'Kepala SMKS Dharma Wanita Kromengan')),
                              const SizedBox(width: 12),
                              Expanded(child: _buildProfileTextField('URL / Path Foto', _profilKepsekFotoUrlCtrl, hint: '/school_assets/kepala_sekolah.jpg')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildProfileTextField('Judul Pokok Sambutan', _profilKepsekJudulCtrl, hint: 'Membangun Kompetensi Kejuruan dengan Karakter Kuat...'),
                const SizedBox(height: 12),
                _buildProfileTextField('Naskah Lengkap Sambutan Kepala Sekolah', _profilKepsekSambutanCtrl, maxLines: 6, hint: 'Tulis sambutan resmi di sini...'),
              ],
            ),
            const SizedBox(height: 16),

            // Card 3: Pengaturan PPDB Online
            _buildProfileSectionCard(
              title: '3. Pengaturan PPDB Online (Penerimaan Siswa Baru)',
              icon: Icons.how_to_reg_outlined,
              iconColor: const Color(0xFF047857),
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Status Penerimaan Siswa Baru (PPDB Online)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text(
                    _profilPpdbStatusVal ? 'Dibuka untuk umum (Pendaftar dapat mendaftar mandiri via web & aplikasi)' : 'Ditutup sementara / Menunggu gelombang berikutnya',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  value: _profilPpdbStatusVal,
                  activeColor: const Color(0xFF047857),
                  onChanged: (val) {
                    if (!mounted) return;
                    setState(() => _profilPpdbStatusVal = val);
                  },
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    Expanded(child: _buildProfileTextField('Tahun Ajaran PPDB', _profilPpdbTahunAjaranCtrl, hint: '2026/2027')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildProfileTextField('Gelombang Pendaftaran', _profilPpdbGelombangCtrl, hint: 'Gelombang 1 (Reguler & Beasiswa)')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildProfileTextField('Target / Kuota Siswa', _profilPpdbKuotaCtrl, hint: '120')),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildProfileTextField('Biaya Pendaftaran / Formulir', _profilPpdbBiayaCtrl, hint: 'Gratis (Bebas Biaya Formulir)')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildProfileTextField('Sumbangan Gedung', _profilPpdbUangGedungCtrl, hint: 'Bebas Uang Gedung 100%')),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildProfileTextField('Link Berkas Brosur PDF', _profilPpdbBrosurCtrl, hint: '/uploads/brosur_ppdb_2026.pdf')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildProfileTextField('Link Unduh APK Android', _profilPpdbApkCtrl, hint: '/download/DW_REV_4_0.apk')),
                  ],
                ),
                const SizedBox(height: 12),
                _buildProfileTextField('Catatan / Promo Calon Siswa Baru', _profilPpdbCatatanCtrl, hint: 'Dapatkan seragam praktik gratis untuk 50 pendaftar pertama!'),
              ],
            ),
            const SizedBox(height: 16),

            // Card 4: Fasilitas & Keunggulan Khusus (4 Kartu Banner)
            _buildProfileSectionCard(
              title: '4. Fasilitas & Keunggulan Khusus Calon Siswa (4 Kartu Banner)',
              icon: Icons.stars_rounded,
              iconColor: const Color(0xFFD97706),
              children: [
                Row(
                  children: [
                    Expanded(child: _buildProfileTextField('Kartu 1 - Judul', _profilFasil1TitleCtrl, hint: 'Bebas Uang Gedung')),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: _buildProfileTextField('Kartu 1 - Keterangan', _profilFasil1DescCtrl, hint: 'Bebas pungutan sumbangan pembangunan gedung bagi seluruh pendaftar.')),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildProfileTextField('Kartu 2 - Judul', _profilFasil2TitleCtrl, hint: 'Beasiswa Prestasi')),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: _buildProfileTextField('Kartu 2 - Keterangan', _profilFasil2DescCtrl, hint: 'Tersedia beasiswa rapor, tahfidz Qur’an, dan beasiswa kurang mampu.')),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildProfileTextField('Kartu 3 - Judul', _profilFasil3TitleCtrl, hint: 'Bursa Kerja Khusus')),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: _buildProfileTextField('Kartu 3 - Keterangan', _profilFasil3DescCtrl, hint: 'Penyaluran langsung kerja ke 15+ mitra DU/DI ternama Jawa Timur.')),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildProfileTextField('Kartu 4 - Judul', _profilFasil4TitleCtrl, hint: 'Free Akses Hotspot')),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: _buildProfileTextField('Kartu 4 - Keterangan', _profilFasil4DescCtrl, hint: 'Lab komputer full AC, internet gigabit, dan bengkel praktik motor lengkap.')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Card 5: Program Keahlian Vokasi
            _buildProfileSectionCard(
              title: '5. Program Keahlian Unggulan (TSM & TKJ)',
              icon: Icons.two_wheeler_rounded,
              iconColor: const Color(0xFFEA580C),
              children: [
                const Text('A. TEKNIK SEPEDA MOTOR (TSM)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFEA580C))),
                const SizedBox(height: 8),
                _buildProfileTextField('Subjudul / Akreditasi Industri', _profilTsmSubCtrl, hint: 'Standar Astra Honda (AHASS)'),
                const SizedBox(height: 8),
                _buildProfileTextField('Deskripsi Singkat', _profilTsmDescCtrl, maxLines: 2, hint: 'Mencetak mekanik andal dan teknisi injeksi modern...'),
                const SizedBox(height: 8),
                _buildProfileTextField('Prospek Karier Lulusan', _profilTsmProspekCtrl, hint: 'Mekanik Sepeda Motor, Service Advisor, Modifikator...'),
                const Divider(height: 24),
                const Text('B. TEKNIK KOMPUTER & JARINGAN (TKJ)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0284C7))),
                const SizedBox(height: 8),
                _buildProfileTextField('Subjudul / Akreditasi Industri', _profilTkjSubCtrl, hint: 'Mikrotik Academy & Fiber Optic'),
                const SizedBox(height: 8),
                _buildProfileTextField('Deskripsi Singkat', _profilTkjDescCtrl, maxLines: 2, hint: 'Menguasai perakitan komputer, instalasi Linux/Windows...'),
                const SizedBox(height: 8),
                _buildProfileTextField('Prospek Karier Lulusan', _profilTkjProspekCtrl, hint: 'Network Administrator, Teknisi ISP / Fiber Optic...'),
              ],
            ),
            const SizedBox(height: 16),

            // Card 6: Kontak & Lokasi
            _buildProfileSectionCard(
              title: '6. Kontak, WhatsApp PPDB & Lokasi Google Maps',
              icon: Icons.contact_phone_outlined,
              iconColor: const Color(0xFF059669),
              children: [
                Row(
                  children: [
                    Expanded(child: _buildProfileTextField('No. WhatsApp PPDB (Awali 62)', _profilWaPpdbCtrl, hint: '6285700000000')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildProfileTextField('Email Resmi Sekolah', _profilEmailCtrl, hint: 'smk.kromengan0735@gmail.com')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildProfileTextField('Telepon Kantor', _profilTeleponCtrl, hint: '(0341) 385555')),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(flex: 2, child: _buildProfileTextField('Alamat Kampus', _profilAlamatCtrl, hint: 'Jl. Nailun Selatan No. 22, Kromengan, Malang')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildProfileTextField('Jam Pelayanan', _profilJamLayananCtrl, hint: 'Senin - Sabtu: 07:00 - 15:00 WIB')),
                  ],
                ),
                const SizedBox(height: 12),
                _buildProfileTextField('Google Maps Embed URL', _profilMapsCtrl, hint: 'https://maps.google.com/maps?...'),
              ],
            ),
            const SizedBox(height: 16),

            // Card 7: Visi & Misi Lembaga
            _buildProfileSectionCard(
              title: '7. Visi & Misi Pendidikan Vokasi (smkdw.id)',
              icon: Icons.flag_outlined,
              iconColor: const Color(0xFF0284C7),
              children: [
                _buildProfileTextField(
                  'Visi Lembaga',
                  _profilVisiCtrl,
                  maxLines: 3,
                  hint: 'Tuliskan visi resmi sekolah...',
                ),
                const SizedBox(height: 12),
                _buildProfileTextField(
                  'Misi Sekolah (1 baris untuk 1 poin misi)',
                  _profilMisiCtrl,
                  maxLines: 5,
                  hint: 'Baris 1: Poin misi pertama\nBaris 2: Poin misi kedua...',
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Bottom Big Save Button
            ElevatedButton.icon(
              onPressed: _isSavingProfileCms ? null : _saveSchoolProfileToApi,
              icon: _isSavingProfileCms
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.cloud_done_rounded, color: Colors.white, size: 22),
              label: const Text(
                'SIMPAN SEMUA PENGATURAN PROFIL smkdw.id & PPDB ONLINE',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF047857),
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 3,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSectionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTextField(String label, TextEditingController controller, {int maxLines = 1, String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFF334155))),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF047857), width: 1.5)),
          ),
        ),
      ],
    );
  }
}
