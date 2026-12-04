import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/kop_surat_config.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/animated_smk_mascot.dart';

class KopSuratTab extends StatefulWidget {
  const KopSuratTab({super.key});

  @override
  State<KopSuratTab> createState() => _KopSuratTabState();
}

class _KopSuratTabState extends State<KopSuratTab> {
  late TextEditingController _instansiAtasCtrl;
  late TextEditingController _namaYayasanCtrl;
  late TextEditingController _namaSekolahCtrl;
  late TextEditingController _npsnNssCtrl;
  late TextEditingController _jurusanKopCtrl;
  late TextEditingController _alamatKopCtrl;
  late TextEditingController _kontakKopCtrl;
  late TextEditingController _logoKiriCtrl;
  late TextEditingController _logoKananCtrl;
  late TextEditingController _namaKepsekCtrl;
  late TextEditingController _nipKepsekCtrl;
  late TextEditingController _jabatanKepsekCtrl;
  late TextEditingController _kotaSuratCtrl;
  late TextEditingController _stempelTextCtrl;
  late TextEditingController _qrTokenCtrl;

  bool _showLogoKiriVal = true;
  bool _showLogoKananVal = true;
  bool _useQrDigitalVal = true;
  bool _showStempelVal = true;
  String _garisKopVal = 'DOUBLE';

  @override
  void initState() {
    super.initState();
    _initKopSuratControllers();
  }

  void _initKopSuratControllers() {
    _instansiAtasCtrl = TextEditingController(text: KopSuratConfig.instansiAtas);
    _namaYayasanCtrl = TextEditingController(text: KopSuratConfig.namaYayasan);
    _namaSekolahCtrl = TextEditingController(text: KopSuratConfig.namaSekolah);
    _npsnNssCtrl = TextEditingController(text: KopSuratConfig.npsnNss);
    _jurusanKopCtrl = TextEditingController(text: KopSuratConfig.jurusanKop);
    _alamatKopCtrl = TextEditingController(text: KopSuratConfig.alamat);
    _kontakKopCtrl = TextEditingController(text: KopSuratConfig.kontak);
    _logoKiriCtrl = TextEditingController(text: KopSuratConfig.logoKiriUrl);
    _logoKananCtrl = TextEditingController(text: KopSuratConfig.logoKananUrl);
    _namaKepsekCtrl = TextEditingController(text: KopSuratConfig.namaKepsek);
    _nipKepsekCtrl = TextEditingController(text: KopSuratConfig.nipKepsek);
    _jabatanKepsekCtrl = TextEditingController(text: KopSuratConfig.jabatanKepsek);
    _kotaSuratCtrl = TextEditingController(text: KopSuratConfig.kotaSurat);
    _stempelTextCtrl = TextEditingController(text: KopSuratConfig.stempelText);
    _qrTokenCtrl = TextEditingController(text: KopSuratConfig.qrSecurityToken);

    _showLogoKiriVal = KopSuratConfig.showLogoKiri;
    _showLogoKananVal = KopSuratConfig.showLogoKanan;
    _useQrDigitalVal = KopSuratConfig.useQrDigital;
    _showStempelVal = KopSuratConfig.showStempel;
    _garisKopVal = KopSuratConfig.garisKop;

    KopSuratConfig.load().then((_) {
      if (mounted) {
        setState(() {
          _instansiAtasCtrl.text = KopSuratConfig.instansiAtas;
          _namaYayasanCtrl.text = KopSuratConfig.namaYayasan;
          _namaSekolahCtrl.text = KopSuratConfig.namaSekolah;
          _npsnNssCtrl.text = KopSuratConfig.npsnNss;
          _jurusanKopCtrl.text = KopSuratConfig.jurusanKop;
          _alamatKopCtrl.text = KopSuratConfig.alamat;
          _kontakKopCtrl.text = KopSuratConfig.kontak;
          _logoKiriCtrl.text = KopSuratConfig.logoKiriUrl;
          _logoKananCtrl.text = KopSuratConfig.logoKananUrl;
          _namaKepsekCtrl.text = KopSuratConfig.namaKepsek;
          _nipKepsekCtrl.text = KopSuratConfig.nipKepsek;
          _jabatanKepsekCtrl.text = KopSuratConfig.jabatanKepsek;
          _kotaSuratCtrl.text = KopSuratConfig.kotaSurat;
          _stempelTextCtrl.text = KopSuratConfig.stempelText;
          _qrTokenCtrl.text = KopSuratConfig.qrSecurityToken;
          _showLogoKiriVal = KopSuratConfig.showLogoKiri;
          _showLogoKananVal = KopSuratConfig.showLogoKanan;
          _useQrDigitalVal = KopSuratConfig.useQrDigital;
          _showStempelVal = KopSuratConfig.showStempel;
          _garisKopVal = KopSuratConfig.garisKop;
        });
      }
    });
  }

  @override
  void dispose() {
    _instansiAtasCtrl.dispose();
    _namaYayasanCtrl.dispose();
    _namaSekolahCtrl.dispose();
    _npsnNssCtrl.dispose();
    _jurusanKopCtrl.dispose();
    _alamatKopCtrl.dispose();
    _kontakKopCtrl.dispose();
    _logoKiriCtrl.dispose();
    _logoKananCtrl.dispose();
    _namaKepsekCtrl.dispose();
    _nipKepsekCtrl.dispose();
    _jabatanKepsekCtrl.dispose();
    _kotaSuratCtrl.dispose();
    _stempelTextCtrl.dispose();
    _qrTokenCtrl.dispose();
    super.dispose();
  }

  void _updateKopPreview() {
    setState(() {
      KopSuratConfig.instansiAtas = _instansiAtasCtrl.text;
      KopSuratConfig.namaYayasan = _namaYayasanCtrl.text;
      KopSuratConfig.namaSekolah = _namaSekolahCtrl.text;
      KopSuratConfig.npsnNss = _npsnNssCtrl.text;
      KopSuratConfig.jurusanKop = _jurusanKopCtrl.text;
      KopSuratConfig.alamat = _alamatKopCtrl.text;
      KopSuratConfig.kontak = _kontakKopCtrl.text;
      KopSuratConfig.logoKiriUrl = _logoKiriCtrl.text;
      KopSuratConfig.logoKananUrl = _logoKananCtrl.text;
      KopSuratConfig.namaKepsek = _namaKepsekCtrl.text;
      KopSuratConfig.nipKepsek = _nipKepsekCtrl.text;
      KopSuratConfig.jabatanKepsek = _jabatanKepsekCtrl.text;
      KopSuratConfig.kotaSurat = _kotaSuratCtrl.text;
      KopSuratConfig.qrSecurityToken = _qrTokenCtrl.text;
      KopSuratConfig.stempelText = _stempelTextCtrl.text;
      KopSuratConfig.showLogoKiri = _showLogoKiriVal;
      KopSuratConfig.showLogoKanan = _showLogoKananVal;
      KopSuratConfig.useQrDigital = _useQrDigitalVal;
      KopSuratConfig.showStempel = _showStempelVal;
      KopSuratConfig.garisKop = _garisKopVal;
    });
  }

  Future<void> _saveKopSuratSettings() async {
    _updateKopPreview();
    await KopSuratConfig.save();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Sukses! Pengaturan Kop Surat, Logo, Header, dan TTD Digital QR berhasil disimpan dan tersinkronisasi ke seluruh modul persuratan.',
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF107C41),
        duration: const Duration(seconds: 4),
      ),
    );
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
              title: 'PENGATURAN KOP SURAT & TTD DIGITAL 📜',
              subtitle: 'Kustomisasi kop surat resmi kedinasan, logo ganda, header institusi, serta Tanda Tangan Elektronik (TTE QR Code BSrE) yang terhubung langsung ke modul persuratan.',
            ),
            const SizedBox(height: 14),

            // Top Action Toolbar
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF107C41).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.verified, color: Color(0xFF107C41), size: 22),
                        ),
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Status Sinkronisasi Modul Surat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            Text('Terhubung Otomatis ke 50 Template Dokumen', style: TextStyle(fontSize: 11, color: Color(0xFF107C41), fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _instansiAtasCtrl.text = 'PEMERINTAH PROVINSI JAWA TIMUR\nDINAS PENDIDIKAN';
                              _namaYayasanCtrl.text = 'YAYASAN DHARMA WANITA KROMENGAN';
                              _namaSekolahCtrl.text = 'SMK DHARMA WANITA KROMENGAN';
                              _npsnNssCtrl.text = 'NPSN: 20517748 • NSS: 324051807021 • STATUS: TERAKREDITASI "B"';
                              _jurusanKopCtrl.text = 'Kompetensi Keahlian: Teknik Sepeda Motor (TSM) • Teknik Komputer & Jaringan (TKJ)';
                              _alamatKopCtrl.text = 'Jl. Nailun No. 20, Desa Ngadirejo, Kec. Kromengan, Kab. Malang, Jawa Timur 65165';
                              _kontakKopCtrl.text = 'Telp: (0341) 395990 • Email: smk.dharmawanita.kromengan@gmail.com • Web: smkdwkromengan.sch.id';
                              _logoKiriCtrl.text = 'assets/icons/icon.png';
                              _logoKananCtrl.text = '';
                              _namaKepsekCtrl.text = 'Drs. H. Bagus Tri Wibowo, M.Pd.';
                              _nipKepsekCtrl.text = '19740815 199903 1 005';
                              _jabatanKepsekCtrl.text = 'Kepala SMK Dharma Wanita Kromengan';
                              _kotaSuratCtrl.text = 'Kromengan, Kab. Malang';
                              _showLogoKiriVal = true;
                              _showLogoKananVal = true;
                              _useQrDigitalVal = true;
                              _showStempelVal = true;
                              _garisKopVal = 'DOUBLE';
                            });
                          },
                          icon: const Icon(Icons.restart_alt, size: 16),
                          label: const Text('Reset Standar SMK DW', style: TextStyle(fontSize: 12)),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => context.push('/cetak-surat'),
                          icon: const Icon(Icons.print, size: 16, color: Colors.white),
                          label: const Text('Uji di Modul Cetak Surat', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                        ),
                        ElevatedButton.icon(
                          onPressed: _saveKopSuratSettings,
                          icon: const Icon(Icons.save, size: 16, color: Colors.white),
                          label: const Text('Simpan & Terapkan', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF107C41)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // FORM SECTION 1: HEADER LEMBAGA & KOP
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.apartment, color: Colors.blue, size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Text('1. Identitas Lembaga & Header Teks Kop Surat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _instansiAtasCtrl,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Instansi Pembina / Dinas Pendidikan *',
                        hintText: 'PEMERINTAH PROVINSI JAWA TIMUR\nDINAS PENDIDIKAN',
                        prefixIcon: const Icon(Icons.account_balance, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      onChanged: (_) => _updateKopPreview(),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _namaYayasanCtrl,
                            decoration: InputDecoration(
                              labelText: 'Nama Yayasan / Badan Penyelenggara',
                              hintText: 'YAYASAN DHARMA WANITA KROMENGAN',
                              prefixIcon: const Icon(Icons.corporate_fare, size: 20),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            onChanged: (_) => _updateKopPreview(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _namaSekolahCtrl,
                            decoration: InputDecoration(
                              labelText: 'Nama Resmi Sekolah *',
                              hintText: 'SMK DHARMA WANITA KROMENGAN',
                              prefixIcon: const Icon(Icons.school, size: 20),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            onChanged: (_) => _updateKopPreview(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 6,
                          child: TextField(
                            controller: _npsnNssCtrl,
                            decoration: InputDecoration(
                              labelText: 'NPSN, NSS & Status Akreditasi',
                              hintText: 'NPSN: 20517748 • NSS: 324051807021 • STATUS: TERAKREDITASI "B"',
                              prefixIcon: const Icon(Icons.verified_outlined, size: 20),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            onChanged: (_) => _updateKopPreview(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 6,
                          child: TextField(
                            controller: _jurusanKopCtrl,
                            decoration: InputDecoration(
                              labelText: 'Kompetensi Keahlian Sekolah',
                              hintText: 'Kompetensi: TSM & TKJ',
                              prefixIcon: const Icon(Icons.engineering_outlined, size: 20),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            onChanged: (_) => _updateKopPreview(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _alamatKopCtrl,
                      decoration: InputDecoration(
                        labelText: 'Alamat Lengkap Domisili Sekolah *',
                        hintText: 'Jl. Nailun No. 20, Desa Ngadirejo, Kec. Kromengan, Kab. Malang',
                        prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      onChanged: (_) => _updateKopPreview(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _kontakKopCtrl,
                      decoration: InputDecoration(
                        labelText: 'Kontak Resmi (Telepon, Email, Website) *',
                        hintText: 'Telp: (0341) 395990 • Email: ... • Web: smkdwkromengan.sch.id',
                        prefixIcon: const Icon(Icons.contact_mail_outlined, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      onChanged: (_) => _updateKopPreview(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // FORM SECTION 2: LOGO & FORMAT GARIS PEMBATAS
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.image_outlined, color: Color(0xFFF59E0B), size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Text('2. Logo Sekolah & Format Garis Pembatas Kop', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Pengaturan Logo Kiri
                        Expanded(
                          child: Container(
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
                                    const Text('Logo Kiri (Tut Wuri / Pemprov)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    Switch(
                                      value: _showLogoKiriVal,
                                      onChanged: (val) {
                                        setState(() => _showLogoKiriVal = val);
                                        _updateKopPreview();
                                      },
                                    ),
                                  ],
                                ),
                                TextField(
                                  controller: _logoKiriCtrl,
                                  style: const TextStyle(fontSize: 11),
                                  decoration: InputDecoration(
                                    labelText: 'URL Link Gambar Logo Kiri',
                                    prefixIcon: const Icon(Icons.link, size: 16),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  ),
                                  onChanged: (_) => _updateKopPreview(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Pengaturan Logo Kanan
                        Expanded(
                          child: Container(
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
                                    const Text('Logo Kanan (SMK Dharma Wanita)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    Switch(
                                      value: _showLogoKananVal,
                                      onChanged: (val) {
                                        setState(() => _showLogoKananVal = val);
                                        _updateKopPreview();
                                      },
                                    ),
                                  ],
                                ),
                                TextField(
                                  controller: _logoKananCtrl,
                                  style: const TextStyle(fontSize: 11),
                                  decoration: InputDecoration(
                                    labelText: 'URL Logo Custom (Kosongkan utk Logo Default)',
                                    prefixIcon: const Icon(Icons.link, size: 16),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  ),
                                  onChanged: (_) => _updateKopPreview(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Model Garis Pembatas
                    Row(
                      children: [
                        const Text('Model Garis Pembatas Kop:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _garisKopVal,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'DOUBLE', child: Text('Garis Ganda Dinas Standar (Tebal & Tipis)', style: TextStyle(fontSize: 12))),
                              DropdownMenuItem(value: 'SINGLE_THICK', child: Text('Garis Tunggal Hitam Tegas', style: TextStyle(fontSize: 12))),
                              DropdownMenuItem(value: 'GOLD_ACCENT', child: Text('Garis Emas Vokasi & Biru Navy', style: TextStyle(fontSize: 12))),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _garisKopVal = val);
                                _updateKopPreview();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // FORM SECTION 3: TTD DIGITAL & QR BSrE
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF107C41).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.qr_code_2, color: Color(0xFF107C41), size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Text('3. Tanda Tangan Digital & Verifikasi QR (BSrE BSSN)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          flex: 6,
                          child: TextField(
                            controller: _namaKepsekCtrl,
                            decoration: InputDecoration(
                              labelText: 'Nama Lengkap Pejabat Penandatangan *',
                              hintText: 'Drs. H. Bagus Tri Wibowo, M.Pd.',
                              prefixIcon: const Icon(Icons.person_pin, size: 20),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            onChanged: (_) => _updateKopPreview(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 6,
                          child: TextField(
                            controller: _nipKepsekCtrl,
                            decoration: InputDecoration(
                              labelText: 'NIP / NIY / NUPTK *',
                              hintText: '19740815 199903 1 005',
                              prefixIcon: const Icon(Icons.badge_outlined, size: 20),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            onChanged: (_) => _updateKopPreview(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 6,
                          child: TextField(
                            controller: _jabatanKepsekCtrl,
                            decoration: InputDecoration(
                              labelText: 'Jabatan Resmi Penandatangan',
                              hintText: 'Kepala SMK Dharma Wanita Kromengan',
                              prefixIcon: const Icon(Icons.work_outline, size: 20),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            onChanged: (_) => _updateKopPreview(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 6,
                          child: TextField(
                            controller: _kotaSuratCtrl,
                            decoration: InputDecoration(
                              labelText: 'Kota Penandatanganan Dokumen',
                              hintText: 'Kromengan, Kab. Malang',
                              prefixIcon: const Icon(Icons.location_city, size: 20),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            onChanged: (_) => _updateKopPreview(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.04),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.blue.withOpacity(0.2)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Gunakan QR Digital (TTE E-Sign)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    Text('Barcode BSrE terverifikasi di dokumen', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                  ],
                                ),
                                Switch(
                                  value: _useQrDigitalVal,
                                  onChanged: (val) {
                                    setState(() => _useQrDigitalVal = val);
                                    _updateKopPreview();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF7C3AED).withOpacity(0.04),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.2)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Sertakan Cap Stempel Sekolah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    Text('Stempel bulat ungu resmi lembaga', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                  ],
                                ),
                                Switch(
                                  value: _showStempelVal,
                                  onChanged: (val) {
                                    setState(() => _showStempelVal = val);
                                    _updateKopPreview();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _qrTokenCtrl,
                      decoration: InputDecoration(
                        labelText: 'Passphrase Token Kriptografi (SHA-256 Validasi)',
                        prefixIcon: const Icon(Icons.key, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      onChanged: (_) => _updateKopPreview(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // LIVE PRATINJAU DOKUMEN SURAT RESMI (LEMBAR A4)
            Row(
              children: [
                const Icon(Icons.visibility_outlined, size: 20, color: AppColors.primaryNavy),
                const SizedBox(width: 8),
                const Text(
                  'Pratinjau Langsung Kop Surat & TTD Digital (Kertas A4)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF107C41).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('Live Sync ke Modul Surat', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF107C41))),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Kertas Dokumen A4 Realistis
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  // Kop Surat Widget
                  KopSuratConfig.buildKopSuratWidget(),
                  const SizedBox(height: 20),

                  // Contoh Judul Dokumen
                  const Text(
                    'SURAT KETERANGAN RESMI SEKOLAH',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Nomor: 421.5/028/SMK-DW/IX/2026',
                    style: TextStyle(fontFamily: 'serif', fontSize: 11),
                  ),
                  const SizedBox(height: 16),

                  // Contoh Isi Surat
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Yang bertanda tangan di bawah ini ${_jabatanKepsekCtrl.text}, dengan ini menerangkan dengan sesungguhnya bahwa data lembaga dan penandatanganan surat kedinasan ini telah tervalidasi secara resmi.',
                          style: const TextStyle(fontFamily: 'serif', fontSize: 11.5, height: 1.5),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Dokumen elektronik ini sah dan berkekuatan hukum sesuai dengan UU ITE No. 11 Tahun 2008 Pasal 5 & 11 serta regulasi Balai Sertifikasi Elektronik (BSrE).',
                          style: TextStyle(fontFamily: 'serif', fontSize: 11, fontStyle: FontStyle.italic, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // TTD Digital Widget
                  KopSuratConfig.buildTtdDigitalWidget(
                    context: context,
                    tanggalSurat: '29 September 2026',
                    nomorSurat: '421.5/028/SMK-DW/IX/2026',
                    namaDokumen: 'Surat Keterangan Resmi Sekolah',
                    namaSiswaAtauPenerima: 'Semua Civitas Akademika',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Bottom Save & Action
            Center(
              child: ElevatedButton.icon(
                onPressed: _saveKopSuratSettings,
                icon: const Icon(Icons.cloud_upload, color: Colors.white, size: 20),
                label: const Text('Simpan Seluruh Pengaturan & Terapkan ke Modul Surat', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF107C41),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

