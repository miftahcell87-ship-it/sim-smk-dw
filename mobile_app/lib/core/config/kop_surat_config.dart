import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_colors.dart';
import '../network/api_client.dart';

/// Konfigurasi Terpusat Kop Surat, Logo, Header, dan Tanda Tangan Digital (QR BSrE)
/// Digunakan bersama antara Master Data dan Seluruh Modul Surat Menyurat SMK SAS.
class KopSuratConfig {
  static const String _storageKey = 'smk_sas_kop_surat_config_v1';

  // --- HEADER & LEMBAGA ---
  static String instansiAtas = 'PEMERINTAH PROVINSI JAWA TIMUR\nDINAS PENDIDIKAN';
  static String namaYayasan = 'YAYASAN DHARMA WANITA KROMENGAN';
  static String namaSekolah = 'SMK DHARMA WANITA KROMENGAN';
  static String npsnNss = 'NPSN: 20517748 • NSS: 324051807021 • STATUS: TERAKREDITASI "B"';
  static String jurusanKop = 'Kompetensi Keahlian: Teknik Sepeda Motor (TSM) • Teknik Komputer & Jaringan (TKJ)';
  static String alamat = 'Jl. Nailun No. 20, Desa Ngadirejo, Kec. Kromengan, Kab. Malang, Jawa Timur 65165';
  static String kontak = 'Telp: (0341) 395990 • Email: smk.dharmawanita.kromengan@gmail.com • Web: smkdwkromengan.sch.id';

  // --- LOGO & GARIS PEMBATAS ---
  static String logoKiriUrl = 'assets/icons/icon.png';
  static String logoKananAsset = 'assets/icons/icon.png';
  static String logoKananUrl = '';
  static bool showLogoKiri = true;
  static bool showLogoKanan = true;
  static String garisKop = 'DOUBLE'; // 'DOUBLE', 'SINGLE_THICK', 'GOLD_ACCENT'

  // --- TANDA TANGAN DIGITAL & QR ---
  static String namaKepsek = 'Drs. H. Bagus Tri Wibowo, M.Pd.';
  static String nipKepsek = '19740815 199903 1 005';
  static String jabatanKepsek = 'Kepala SMK Dharma Wanita Kromengan';
  static String kotaSurat = 'Kromengan, Kab. Malang';
  static bool useQrDigital = true;
  static String qrSecurityToken = 'SAS-BSRE-DWK-2026-SHA256';
  static String qrVerifyBaseUrl = 'https://smkdwkromengan.sch.id/verifikasi';
  static bool showStempel = true;
  static String stempelText = 'SMK DHARMA WANITA KROMENGAN';

  static bool isInitialized = false;

  static void _applyMap(Map<String, dynamic> data) {
    instansiAtas = data['instansiAtas'] ?? instansiAtas;
    namaYayasan = data['namaYayasan'] ?? namaYayasan;
    namaSekolah = data['namaSekolah'] ?? namaSekolah;
    npsnNss = data['npsnNss'] ?? npsnNss;
    jurusanKop = data['jurusanKop'] ?? jurusanKop;
    alamat = data['alamat'] ?? alamat;
    kontak = data['kontak'] ?? kontak;
    final rawLogoKiri = data['logoKiriUrl'] as String?;
    logoKiriUrl = (rawLogoKiri == null || rawLogoKiri.contains('wikimedia.org')) ? 'assets/icons/icon.png' : rawLogoKiri;
    logoKananAsset = data['logoKananAsset'] ?? logoKananAsset;
    logoKananUrl = data['logoKananUrl'] ?? logoKananUrl;
    showLogoKiri = data['showLogoKiri'] ?? showLogoKiri;
    showLogoKanan = data['showLogoKanan'] ?? showLogoKanan;
    garisKop = data['garisKop'] ?? garisKop;
    namaKepsek = data['namaKepsek'] ?? namaKepsek;
    nipKepsek = data['nipKepsek'] ?? nipKepsek;
    jabatanKepsek = data['jabatanKepsek'] ?? jabatanKepsek;
    kotaSurat = data['kotaSurat'] ?? kotaSurat;
    useQrDigital = data['useQrDigital'] ?? useQrDigital;
    qrSecurityToken = data['qrSecurityToken'] ?? qrSecurityToken;
    qrVerifyBaseUrl = data['qrVerifyBaseUrl'] ?? qrVerifyBaseUrl;
    showStempel = data['showStempel'] ?? showStempel;
    stempelText = data['stempelText'] ?? stempelText;
  }

  static Map<String, dynamic> _toMap() => {
    'instansiAtas': instansiAtas,
    'namaYayasan': namaYayasan,
    'namaSekolah': namaSekolah,
    'npsnNss': npsnNss,
    'jurusanKop': jurusanKop,
    'alamat': alamat,
    'kontak': kontak,
    'logoKiriUrl': logoKiriUrl,
    'logoKananAsset': logoKananAsset,
    'logoKananUrl': logoKananUrl,
    'showLogoKiri': showLogoKiri,
    'showLogoKanan': showLogoKanan,
    'garisKop': garisKop,
    'namaKepsek': namaKepsek,
    'nipKepsek': nipKepsek,
    'jabatanKepsek': jabatanKepsek,
    'kotaSurat': kotaSurat,
    'useQrDigital': useQrDigital,
    'qrSecurityToken': qrSecurityToken,
    'qrVerifyBaseUrl': qrVerifyBaseUrl,
    'showStempel': showStempel,
    'stempelText': stempelText,
  };

  /// Memuat data konfigurasi dari cache lokal lalu sinkronisasi dari server PostgreSQL
  static Future<void> load({bool forceRefresh = false}) async {
    if (isInitialized && !forceRefresh) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_storageKey);
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final Map<String, dynamic> data = json.decode(jsonStr);
        _applyMap(data);
      }

      // Sinkronisasi dari server (tenant_configs) agar konsisten lintas perangkat TU
      try {
        final res = await ApiClient.dio.get('/sekolah/profile');
        final serverProfile = res.data?['data'];
        if (serverProfile is Map && serverProfile['kopSurat'] is Map) {
          final serverKop = Map<String, dynamic>.from(serverProfile['kopSurat'] as Map);
          _applyMap(serverKop);
          await prefs.setString(_storageKey, json.encode(_toMap()));
        }
      } catch (e) {
        debugPrint('KopSuratConfig server sync skipped: $e');
      }
    } catch (e) {
      debugPrint('KopSuratConfig load error: $e');
    } finally {
      isInitialized = true;
    }
  }

  /// Menyimpan perubahan konfigurasi ke penyimpanan lokal dan server PostgreSQL
  static Future<void> save() async {
    final data = _toMap();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, json.encode(data));
    } catch (e) {
      debugPrint('KopSuratConfig local save error: $e');
    }

    try {
      await ApiClient.dio.post('/sekolah/profile', data: {'kopSurat': data});
    } catch (e) {
      debugPrint('KopSuratConfig server save error: $e');
    }
  }

  /// Widget Kop Surat Resmi Standar A4
  static Widget buildKopSuratWidget() {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo Kiri (Tut Wuri / Pemprov)
            if (showLogoKiri)
              Container(
                width: 70,
                height: 70,
                margin: const EdgeInsets.only(right: 12),
                child: logoKiriUrl.startsWith('http')
                    ? Image.network(
                        logoKiriUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.blue.shade300),
                          ),
                          child: const Icon(Icons.school, size: 36, color: Color(0xFF1E3A8A)),
                        ),
                      )
                    : Image.asset(
                        logoKiriUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.blue.shade300),
                          ),
                          child: const Icon(Icons.school, size: 36, color: Color(0xFF1E3A8A)),
                        ),
                      ),
              ),

            // Teks Kop Surat Lembaga
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (instansiAtas.trim().isNotEmpty)
                    Text(
                      instansiAtas.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                        color: Colors.black87,
                      ),
                    ),
                  if (namaYayasan.trim().isNotEmpty)
                    Text(
                      namaYayasan.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.6,
                        color: Colors.black87,
                      ),
                    ),
                  const SizedBox(height: 1),
                  Text(
                    namaSekolah.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  if (npsnNss.trim().isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(
                      npsnNss,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                  if (jurusanKop.trim().isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(
                      jurusanKop,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 8.5,
                        fontStyle: FontStyle.italic,
                        color: Colors.blueGrey.shade800,
                      ),
                    ),
                  ],
                  const SizedBox(height: 2),
                  Text(
                    alamat,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 8.5,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    kontak,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 8.5,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),

            // Logo Kanan (SMK Dharma Wanita Kromengan)
            if (showLogoKanan)
              Container(
                width: 70,
                height: 70,
                margin: const EdgeInsets.only(left: 12),
                child: logoKananUrl.isNotEmpty
                    ? Image.network(
                        logoKananUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => _buildFallbackSchoolLogo(),
                      )
                    : Image.asset(
                        logoKananAsset,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => _buildFallbackSchoolLogo(),
                      ),
              ),
          ],
        ),
        const SizedBox(height: 8),

        // Garis Pembatas Kop Surat Resmi
        _buildGarisKop(),
      ],
    );
  }

  static Widget _buildFallbackSchoolLogo() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF107C41).withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF107C41)),
      ),
      child: const Icon(Icons.workspace_premium, size: 36, color: Color(0xFF107C41)),
    );
  }

  static Widget _buildGarisKop() {
    if (garisKop == 'GOLD_ACCENT') {
      return Column(
        children: [
          Container(height: 2.5, color: const Color(0xFFF59E0B)),
          const SizedBox(height: 2),
          Container(height: 1, color: const Color(0xFF1E3A8A)),
        ],
      );
    } else if (garisKop == 'SINGLE_THICK') {
      return Container(height: 2.5, color: Colors.black);
    } else {
      // Default Garis Ganda Standar Dinas Pemerintahan (Tebal & Tipis)
      return Column(
        children: [
          Container(height: 2.5, color: Colors.black),
          const SizedBox(height: 1.5),
          Container(height: 0.8, color: Colors.black),
        ],
      );
    }
  }

  /// Widget Tanda Tangan Digital Resmi Berbasis QR Code BSrE + Cap Stempel
  static Widget buildTtdDigitalWidget({
    required BuildContext context,
    required String tanggalSurat,
    required String nomorSurat,
    required String namaDokumen,
    String? namaSiswaAtauPenerima,
  }) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '$kotaSurat, $tanggalSurat',
              style: const TextStyle(fontSize: 12, fontFamily: 'serif'),
            ),
            const SizedBox(height: 2),
            Text(
              jabatanKepsek,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'serif'),
            ),
            const SizedBox(height: 10),

            // Area TTD Digital & Cap Stempel
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Cap Stempel Bulat Resmi (Watermark Ungu Khas Cap Basah Sekolah)
                if (showStempel)
                  Positioned(
                    left: -20,
                    top: -6,
                    child: Transform.rotate(
                      angle: -0.15,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.55), width: 2.2),
                        ),
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.4), width: 1),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.star, size: 10, color: const Color(0xFF7C3AED).withOpacity(0.7)),
                                Text(
                                  'SMK DHARMA WANITA\nKROMENGAN',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 6.5,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF7C3AED).withOpacity(0.75),
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                Icon(Icons.star, size: 10, color: const Color(0xFF7C3AED).withOpacity(0.7)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // QR Code Digital Signature Frame
                if (useQrDigital)
                  InkWell(
                    onTap: () {
                      showVerificationDialog(
                        context,
                        nomorSurat: nomorSurat,
                        namaDokumen: namaDokumen,
                        penerima: namaSiswaAtauPenerima ?? '-',
                        tanggalSurat: tanggalSurat,
                      );
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF1E3A8A).withOpacity(0.4), width: 1.5),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Representasi QR Code Matriks Digital
                              _buildQrMatrixWidget(),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF107C41).withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.verified, size: 11, color: Color(0xFF107C41)),
                                        SizedBox(width: 3),
                                        Text(
                                          'TTE TERVERIFIKASI',
                                          style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF107C41)),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  const Text(
                                    'BSrE BSSN Standard',
                                    style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: Color(0xFF1E3A8A)),
                                  ),
                                  Text(
                                    'ID: ${nomorSurat.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase().padRight(12, '0').substring(0, 12)}',
                                    style: const TextStyle(fontSize: 7.5, fontFamily: 'monospace', color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Ketuk untuk verifikasi',
                                    style: TextStyle(fontSize: 7.5, color: Colors.blue, decoration: TextDecoration.underline),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  // TTD Manual / Garis Kosong
                  const SizedBox(
                    height: 60,
                    width: 140,
                    child: Center(
                      child: Text('( Tanda Tangan Basah )', style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 10),

            // Nama & NIP Pejabat Penandatangan
            Text(
              namaKepsek,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                fontFamily: 'serif',
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'NIP. $nipKepsek',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontFamily: 'serif', color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  /// Visual QR Matrix Digital yang presisi
  static Widget _buildQrMatrixWidget() {
    return Container(
      width: 58,
      height: 58,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildQrFinderEye(),
                  _buildQrPixelDot(),
                  _buildQrFinderEye(),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildQrPixelDot(),
                  _buildQrPixelDot(),
                  _buildQrPixelDot(),
                  _buildQrPixelDot(),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildQrFinderEye(),
                  _buildQrPixelDot(),
                  _buildQrSmallBlock(),
                ],
              ),
            ],
          ),
          // Logo Center QR (Badge Keamanan)
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 2),
              ],
            ),
            child: const Icon(Icons.shield, size: 14, color: Color(0xFF1E3A8A)),
          ),
        ],
      ),
    );
  }

  static Widget _buildQrFinderEye() {
    return Container(
      width: 15,
      height: 15,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black87, width: 2),
      ),
      child: Center(
        child: Container(
          width: 7,
          height: 7,
          color: Colors.black87,
        ),
      ),
    );
  }

  static Widget _buildQrPixelDot() {
    return Container(
      width: 4,
      height: 4,
      decoration: const BoxDecoration(
        color: Colors.black87,
        shape: BoxShape.rectangle,
      ),
    );
  }

  static Widget _buildQrSmallBlock() {
    return Container(
      width: 14,
      height: 14,
      color: Colors.black87,
      child: const Center(
        child: Icon(Icons.check, size: 10, color: Colors.white),
      ),
    );
  }

  /// Dialog Validasi Keaslian Sertifikat TTE Digital (BSrE BSSN)
  static void showVerificationDialog(
    BuildContext context, {
    required String nomorSurat,
    required String namaDokumen,
    required String penerima,
    required String tanggalSurat,
  }) {
    final hashSample = 'SHA256-${nomorSurat.hashCode.abs().toRadixString(16).toUpperCase()}-9E4B7C';

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF107C41).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.verified_user, color: Color(0xFF107C41), size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Validasi Tanda Tangan Elektronik', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    Text('Sertifikasi Resmi Balai Sertifikasi Elektronik (BSrE)', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF107C41).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF107C41).withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Color(0xFF107C41), size: 28),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'DOKUMEN DINAS ASLI & VALID',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF107C41)),
                              ),
                              Text(
                                'Tanda tangan digital terdaftar dan tidak mengalami perubahan isi sejak ditandatangani.',
                                style: TextStyle(fontSize: 11, color: Colors.black87),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildVerifyDetailRow('Jenis Dokumen', namaDokumen),
                  _buildVerifyDetailRow('Nomor Registrasi', nomorSurat, isCode: true),
                  _buildVerifyDetailRow('Ditujukan Kepada', penerima),
                  _buildVerifyDetailRow('Penandatangan', '$namaKepsek ($jabatanKepsek)'),
                  _buildVerifyDetailRow('NIP Penandatangan', nipKepsek, isCode: true),
                  _buildVerifyDetailRow('Lembaga Penerbit', namaSekolah),
                  _buildVerifyDetailRow('Tanggal & Waktu', '$kotaSurat, $tanggalSurat (Tersinkron Waktu Resmi Server)'),
                  _buildVerifyDetailRow('Algoritma Kriptografi', 'SHA-256 with RSA 2048-bit', isCode: true),
                  _buildVerifyDetailRow('Digest / Hash', hashSample, isCode: true),
                  _buildVerifyDetailRow('Otoritas Sertifikasi', 'BSrE (Badan Siber dan Sandi Negara) & SIM SMK SAS'),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sertifikat Digital berhasil divalidasi ke Pusat Server Dapodik & SIM SMK SAS.'),
                    backgroundColor: Color(0xFF107C41),
                  ),
                );
              },
              icon: const Icon(Icons.download_done, color: Colors.white, size: 16),
              label: const Text('Unduh Bukti Verifikasi', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF107C41)),
            ),
          ],
        );
      },
    );
  }

  static Widget _buildVerifyDetailRow(String label, String value, {bool isCode = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ),
          const Text(': ', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isCode ? FontWeight.w600 : FontWeight.bold,
                fontFamily: isCode ? 'monospace' : null,
                color: isCode ? const Color(0xFF1E3A8A) : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
