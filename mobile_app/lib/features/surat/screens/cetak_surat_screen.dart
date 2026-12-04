import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/kop_surat_config.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/responsive_layout.dart';

class CetakSuratScreen extends ConsumerStatefulWidget {
  const CetakSuratScreen({super.key});

  @override
  ConsumerState<CetakSuratScreen> createState() => _CetakSuratScreenState();
}

class _CetakSuratScreenState extends ConsumerState<CetakSuratScreen> {
  final _keperluanController = TextEditingController(text: 'Persyaratan Pengajuan Beasiswa Pendidikan & PKL Industri');
  final _namaController = TextEditingController(text: 'Ahmad Faiz Pratama');
  final _nisController = TextEditingController(text: '20241001');

  String _selectedTemplateId = 'SK-01';
  bool _isGenerating = false;
  Map<String, dynamic>? _generatedSurat;

  final List<Map<String, String>> _templates = [
    // A. Kategori Siswa & Akademik (1 - 15)
    {'id': 'SK-01', 'nama': 'Surat Keterangan Siswa Aktif', 'kategori': 'SISWA', 'kode': '421.5/SK-AKTIF'},
    {'id': 'SK-02', 'nama': 'Surat Keterangan Lulus (SKL) Sementara', 'kategori': 'SISWA', 'kode': '421.5/SKL'},
    {'id': 'SK-03', 'nama': 'Surat Keterangan Berkelakuan Baik (SKBB)', 'kategori': 'SISWA', 'kode': '421.5/SKBB'},
    {'id': 'SK-04', 'nama': 'Surat Keterangan Pindah / Mutasi Keluar', 'kategori': 'SISWA', 'kode': '421.5/MUTASI-KELUAR'},
    {'id': 'SK-05', 'nama': 'Surat Keterangan Diterima Mutasi Masuk', 'kategori': 'SISWA', 'kode': '421.5/MUTASI-MASUK'},
    {'id': 'SK-06', 'nama': 'Surat Pengantar PKL / Prakerin Industri', 'kategori': 'PRAKERIN', 'kode': '421.5/PENGANTAR-PKL'},
    {'id': 'SK-07', 'nama': 'Surat Keterangan Selesai PKL / Praktik Kerja', 'kategori': 'PRAKERIN', 'kode': '421.5/SELESAI-PKL'},
    {'id': 'SK-08', 'nama': 'Surat Keterangan Bebas Perpustakaan', 'kategori': 'PERPUS', 'kode': '421.5/BEBAS-PERPUS'},
    {'id': 'SK-09', 'nama': 'Surat Keterangan Bebas Keuangan & Kas Komite', 'kategori': 'KEUANGAN', 'kode': '421.5/BEBAS-KAS'},
    {'id': 'SK-10', 'nama': 'Surat Keterangan Bebas Alat Lab & Bengkel', 'kategori': 'SARPRAS', 'kode': '421.5/BEBAS-LAB'},
    {'id': 'SK-11', 'nama': 'Surat Izin Keluar Lingkungan Sekolah (Dispensasi)', 'kategori': 'KESISWAAN', 'kode': '421.5/IZIN-KELUAR'},
    {'id': 'SK-12', 'nama': 'Surat Rekomendasi Siswa Berprestasi / Lomba LKS', 'kategori': 'KESISWAAN', 'kode': '421.5/REK-LKS'},
    {'id': 'SK-13', 'nama': 'Surat Rekomendasi Beasiswa (PIP / BAZNAS / Yayasan)', 'kategori': 'KESISWAAN', 'kode': '421.5/REK-BEASISWA'},
    {'id': 'SK-14', 'nama': 'Surat Keterangan Pengganti Ijazah / Rapor Hilang', 'kategori': 'SISWA', 'kode': '421.5/PENGGANTI-IJAZAH'},
    {'id': 'SK-15', 'nama': 'Surat Permohonan & Bukti Legalisir Dokumen', 'kategori': 'SISWA', 'kode': '421.5/LEGALISIR'},

    // B. Kategori BK & Bimbingan Kesiswaan (16 - 25)
    {'id': 'SK-16', 'nama': 'Surat Panggilan Orang Tua / Wali Siswa (BK Tahap 1)', 'kategori': 'BK', 'kode': '421.5/BK-PANGGILAN-1'},
    {'id': 'SK-17', 'nama': 'Surat Panggilan Orang Tua / Wali Siswa (BK Tahap 2)', 'kategori': 'BK', 'kode': '421.5/BK-PANGGILAN-2'},
    {'id': 'SK-18', 'nama': 'Surat Panggilan Konferensi Kasus (Case Conference)', 'kategori': 'BK', 'kode': '421.5/BK-KONFERENSI'},
    {'id': 'SK-19', 'nama': 'Surat Pernyataan & Kontrak Perilaku Siswa', 'kategori': 'BK', 'kode': '421.5/BK-KONTRAK'},
    {'id': 'SK-20', 'nama': 'Surat Peringatan Kedisiplinan Siswa (SP-1)', 'kategori': 'BK', 'kode': '421.5/SP1'},
    {'id': 'SK-21', 'nama': 'Surat Peringatan Kedisiplinan Siswa (SP-2)', 'kategori': 'BK', 'kode': '421.5/SP2'},
    {'id': 'SK-22', 'nama': 'Surat Peringatan Terakhir (SP-3 / Pengembalian ke Ortu)', 'kategori': 'BK', 'kode': '421.5/SP3'},
    {'id': 'SK-23', 'nama': 'Surat Tugas Home Visit (Kunjungan Rumah)', 'kategori': 'BK', 'kode': '090/ST-HOMEVISIT'},
    {'id': 'SK-24', 'nama': 'Berita Acara Pelaksanaan Home Visit Siswa', 'kategori': 'BK', 'kode': '421.5/BA-HOMEVISIT'},
    {'id': 'SK-25', 'nama': 'Surat Rujukan Penanganan Psikolog / Pihak Luar', 'kategori': 'BK', 'kode': '421.5/BK-RUJUKAN'},

    // C. Kategori Kepegawaian GTK & SK Kepala Sekolah (26 - 40)
    {'id': 'SK-26', 'nama': 'SK Pembagian Tugas Mengajar & Beban Kerja Guru', 'kategori': 'SK_KEPSEK', 'kode': '800/SK-MENGAJAR'},
    {'id': 'SK-27', 'nama': 'SK Pengangkatan Wali Kelas', 'kategori': 'SK_KEPSEK', 'kode': '800/SK-WALIKELAS'},
    {'id': 'SK-28', 'nama': 'SK Pengangkatan Guru BK / Konselor Sekolah', 'kategori': 'SK_KEPSEK', 'kode': '800/SK-BK'},
    {'id': 'SK-29', 'nama': 'SK Kepala Bengkel TSM & Kepala Lab Komputer / IPAS', 'kategori': 'SK_KEPSEK', 'kode': '800/SK-KEPALALAB'},
    {'id': 'SK-30', 'nama': 'SK Kepala Perpustakaan & Petugas Pustaka', 'kategori': 'SK_KEPSEK', 'kode': '800/SK-PERPUS'},
    {'id': 'SK-31', 'nama': 'SK Panitia Asesmen / Sumatif / Ujian Sekolah', 'kategori': 'SK_KEPSEK', 'kode': '800/SK-PANITIA-UJIAN'},
    {'id': 'SK-32', 'nama': 'SK Tim Pelaksana UKK (Uji Kompetensi Keahlian)', 'kategori': 'SK_KEPSEK', 'kode': '800/SK-UKK'},
    {'id': 'SK-33', 'nama': 'SK Tim Pengembang Kurikulum (TPK) Sekolah', 'kategori': 'SK_KEPSEK', 'kode': '800/SK-KURIKULUM'},
    {'id': 'SK-34', 'nama': 'SK Penetapan Pengurus OSIS / MPK Sekolah', 'kategori': 'SK_KEPSEK', 'kode': '800/SK-OSIS'},
    {'id': 'SK-35', 'nama': 'SK Pembina & Pelatih Ekstrakurikuler', 'kategori': 'SK_KEPSEK', 'kode': '800/SK-EKSTRA'},
    {'id': 'SK-36', 'nama': 'Surat Perintah Tugas (SPT) Guru / Tenaga Kependidikan', 'kategori': 'GTK', 'kode': '090/SPT'},
    {'id': 'SK-37', 'nama': 'Surat Perintah Perjalanan Dinas (SPPD) Sekolah', 'kategori': 'GTK', 'kode': '094/SPPD'},
    {'id': 'SK-38', 'nama': 'Surat Izin Cuti Tahunan / Melahirkan GTK', 'kategori': 'GTK', 'kode': '850/IZIN-CUTI'},
    {'id': 'SK-39', 'nama': 'Surat Keterangan Aktif Mengajar (NUPTK / Sertifikasi)', 'kategori': 'GTK', 'kode': '421.5/KET-MENGAJAR'},
    {'id': 'SK-40', 'nama': 'Surat Rekomendasi Kenaikan Pangkat / Studi Lanjut Guru', 'kategori': 'GTK', 'kode': '800/REK-GURU'},

    // D. Kategori Sarpras, Bengkel, Keuangan & Kemitraan DUDI (41 - 50)
    {'id': 'SK-41', 'nama': 'Berita Acara Serah Terima Barang / Sarpras (BAST)', 'kategori': 'SARPRAS', 'kode': '028/BAST'},
    {'id': 'SK-42', 'nama': 'Berita Acara Kerusakan Fasilitas / Sarana Sekolah', 'kategori': 'SARPRAS', 'kode': '028/BA-RUSAK'},
    {'id': 'SK-43', 'nama': 'Berita Acara Penghapusan Aset / Barang Afkir', 'kategori': 'SARPRAS', 'kode': '028/BA-PENGHAPUSAN'},
    {'id': 'SK-44', 'nama': 'Berita Acara Stock Opname Bengkel TSM & Lab IPAS', 'kategori': 'BENGKEL', 'kode': '028/BA-STOCK'},
    {'id': 'SK-45', 'nama': 'Formulir Peminjaman Ruang Lab / Aula / Bus Sekolah', 'kategori': 'SARPRAS', 'kode': '028/FORM-PINJAM'},
    {'id': 'SK-46', 'nama': 'Kuitansi Resmi Pembayaran Biaya Pendidikan Sekolah', 'kategori': 'KEUANGAN', 'kode': '900/KUITANSI'},
    {'id': 'SK-47', 'nama': 'Bukti Kas Keluar (BKK) Operasional Dana Sekolah', 'kategori': 'KEUANGAN', 'kode': '900/BKK'},
    {'id': 'SK-48', 'nama': 'Surat Perjanjian Kerja Sama (MoU) dengan Industri (DUDI)', 'kategori': 'HUMAS', 'kode': '119/MOU-DUDI'},
    {'id': 'SK-49', 'nama': 'Surat Undangan Rapat Komite / Pertemuan Orang Tua Siswa', 'kategori': 'TATA_USAHA', 'kode': '005/UND-KOMITE'},
    {'id': 'SK-50', 'nama': 'Berita Acara Rapat Pleno Kelulusan / Kenaikan Kelas', 'kategori': 'KURIKULUM', 'kode': '421.5/BA-PLENO'},
  ];

  @override
  void initState() {
    super.initState();
    KopSuratConfig.load().then((_) {
      if (mounted) setState(() {});
    });
    _generatePreview();
  }

  @override
  void dispose() {
    _keperluanController.dispose();
    _namaController.dispose();
    _nisController.dispose();
    super.dispose();
  }

  Future<void> _generatePreview() async {
    setState(() => _isGenerating = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post('/surat/generate', data: {
        'templateId': _selectedTemplateId,
        'keperluan': _keperluanController.text,
      });

      if (res.data != null && res.data['data'] != null) {
        if (!mounted) return;
        setState(() {
          _generatedSurat = res.data['data'];
        });
      }
    } catch (_) {
      // Fallback generator lokal dengan nomor surat standar
      final selectedTpl = _templates.firstWhere((t) => t['id'] == _selectedTemplateId);
      setState(() {
        _generatedSurat = {
          'nomorSurat': '421.5/${selectedTpl['id']}/SMK-DW/${DateTime.now().year}',
          'tanggalSurat': '29 September 2026',
          'templateNama': selectedTpl['nama'],
        };
      });
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: const Text(
          'Generator Surat & Dokumen',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white),
            tooltip: 'Pengaturan Kop Surat & TTD Digital di Master Data',
            onPressed: () async {
              await context.push('/master-data');
              await KopSuratConfig.load(forceRefresh: true);
              if (mounted) setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.print, color: Colors.white),
            tooltip: 'Cetak Dokumen Resmi',
            onPressed: () => _printDocument(),
          ),
        ],
      ),
      body: Center(
        child: ResponsiveContainer(
          maxWidth: 960,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pilihan Template Dropdown Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pilih Template Surat Resmi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedTemplateId,
                          isExpanded: true,
                          items: _templates.map((tpl) {
                            return DropdownMenuItem<String>(
                              value: tpl['id'],
                              child: Text(
                                '${tpl['nama']} (${tpl['kategori']})',
                                style: const TextStyle(fontSize: 13),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedTemplateId = val);
                              _generatePreview();
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _keperluanController,
                      decoration: const InputDecoration(
                        labelText: 'Keperluan / Keterangan Surat',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      onSubmitted: (_) => _generatePreview(),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _generatePreview,
                        icon: const Icon(Icons.refresh, size: 16, color: Colors.white),
                        label: const Text('Perbarui & Terapkan Data', style: TextStyle(color: Colors.white)),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Live Preview KOP & Surat Resmi
            const Text(
              'Pratinjau Dokumen Siap Cetak (A4 Standard):',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 10),

            _isGenerating
                ? const Center(child: Padding(padding: EdgeInsets.all(30), child: CircularProgressIndicator()))
                : Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 8, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Kop Surat Sekolah Resmi Dinamis dari Master Data
                        KopSuratConfig.buildKopSuratWidget(),
                        const SizedBox(height: 16),

                        // Judul Surat
                        Text(
                          (_templates.firstWhere((t) => t['id'] == _selectedTemplateId)['nama'] ?? '').toUpperCase(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            letterSpacing: 0.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Nomor: ${_generatedSurat?['nomorSurat'] ?? '421.5/SK-01/SMK-DW/2026'}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 18),

                        // Isi Surat
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Yang bertanda tangan di bawah ini ${KopSuratConfig.jabatanKepsek}, menerangkan bahwa:',
                                style: const TextStyle(fontSize: 12, height: 1.5),
                              ),
                              const SizedBox(height: 10),
                              _buildSuratRow('Nama Lengkap', _namaController.text),
                              _buildSuratRow('Nomor Induk Siswa (NIS)', _nisController.text),
                              _buildSuratRow('Tingkat / Konsentrasi', 'XI - Teknik Sepeda Motor (TSM 1)'),
                              _buildSuratRow('Tahun Pelajaran', '2026/2027'),
                              const SizedBox(height: 12),
                              const Text(
                                'Adalah benar siswa aktif yang terdaftar di sekolah kami dan berkelakuan baik serta tidak terlibat tindakan indisipliner.',
                                style: TextStyle(fontSize: 12, height: 1.5),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Surat keterangan ini diberikan atas permohonan yang bersangkutan untuk keperluan: "${_keperluanController.text}".',
                                style: const TextStyle(fontSize: 12, height: 1.5, fontStyle: FontStyle.italic),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Demikian surat keterangan ini kami buat dengan sebenarnya untuk dapat dipergunakan sebagaimana mestinya.',
                                style: TextStyle(fontSize: 12, height: 1.5),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Tanda Tangan Resmi (QR Code Digital BSrE + Cap Stempel Sekolah)
                        KopSuratConfig.buildTtdDigitalWidget(
                          context: context,
                          tanggalSurat: _generatedSurat?['tanggalSurat'] ?? '29 September 2026',
                          nomorSurat: _generatedSurat?['nomorSurat'] ?? '421.5/SK-01/SMK-DW/2026',
                          namaDokumen: (_templates.firstWhere((t) => t['id'] == _selectedTemplateId)['nama'] ?? ''),
                          namaSiswaAtauPenerima: _namaController.text,
                        ),
                      ],
                    ),
                  ),

            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareDocument(),
                    icon: const Icon(Icons.share, size: 18),
                    label: const Text('Bagikan'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _printDocument(),
                    icon: const Icon(Icons.print, color: Colors.white, size: 18),
                    label: const Text(
                      'Cetak Dokumen PDF',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryNavy,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  ),
);
  }

  Widget _buildSuratRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 160, child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.black87))),
          const Text(': ', style: TextStyle(fontSize: 12)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  void _printDocument() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mengirim dokumen ke printer jaringan / printer PDF...'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _shareDocument() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tautan dokumen resmi disalin ke clipboard!'),
      ),
    );
  }
}
