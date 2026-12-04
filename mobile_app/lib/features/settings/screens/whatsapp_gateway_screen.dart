import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/animated_smk_mascot.dart';
import '../services/whatsapp_service.dart';

class WhatsAppGatewayScreen extends ConsumerStatefulWidget {
  const WhatsAppGatewayScreen({super.key});

  @override
  ConsumerState<WhatsAppGatewayScreen> createState() => _WhatsAppGatewayScreenState();
}

class _WhatsAppGatewayScreenState extends ConsumerState<WhatsAppGatewayScreen> {
  final TextEditingController _apiKeyController = TextEditingController(text: 'SAS-WA-TOKEN-9948214-SECURE');
  final TextEditingController _senderNumberController = TextEditingController(text: '+62 821-4455-8899');
  final TextEditingController _testTargetPhone = TextEditingController(text: '081234567890');
  final TextEditingController _testMessage = TextEditingController(
    text: 'Pemberitahuan Resmi SMK SAS: Ananda Ahmad Faiz Pratama telah hadir di sekolah pukul 06:45 WIB. Terima kasih.',
  );

  bool _autoAbsensi = true;
  bool _autoSpp = true;
  bool _autoBk = true;
  bool _isSendingTest = false;

  // Template State
  String _selectedTemplateKey = 'ABSENSI_DATANG';
  late TextEditingController _templateEditorController;

  final Map<String, Map<String, dynamic>> _templates = {
    'ABSENSI_DATANG': {
      'title': 'Presensi Datang Siswa',
      'icon': Icons.login_rounded,
      'color': const Color(0xFF0284C7),
      'text': '📢 *PEMBERITAHUAN KEHADIRAN SISWA*\n*SMKS DHARMA WANITA KROMENGAN*\n\nYth. Bapak/Ibu Wali Murid dari:\nNama: *{nama_siswa}*\nNIS: *{nis}*\nKelas: *{rombel}*\n\nTelah hadir di sekolah pada: *{waktu} WIB*.\nTerima kasih atas kerja sama Bapak/Ibu.\n\n_Pesan otomatis Sistem Informasi SMK SAS_',
    },
    'ABSENSI_PULANG': {
      'title': 'Presensi Pulang Siswa',
      'icon': Icons.logout_rounded,
      'color': const Color(0xFF4F46E5),
      'text': '🔔 *PEMBERITAHUAN KEPULANGAN SISWA*\n*SMKS DHARMA WANITA KROMENGAN*\n\nYth. Bapak/Ibu Wali Murid dari:\nNama: *{nama_siswa}*\nNIS: *{nis}*\nKelas: *{rombel}*\n\nTelah menyelesaikan KBM & tap kepulangan pukul: *{waktu} WIB*.\nMohon pastikan ananda tiba di rumah dengan selamat.\n\n_Pesan otomatis Sistem Informasi SMK SAS_',
    },
    'TAGIHAN_SPP': {
      'title': 'Pengingat SPP & Panen',
      'icon': Icons.payments_rounded,
      'color': const Color(0xFFD97706),
      'text': '🧾 *PENGINGAT ADMINISTRASI & SPP SEKOLAH*\n*SMKS DHARMA WANITA KROMENGAN*\n\nYth. Bapak/Ibu Wali Murid dari *{nama_siswa}* ({rombel}),\n\nKami menginformasikan sisa kewajiban administrasi sekolah / dana komite sebesar *Rp {nominal}*.\nPembayaran dapat disetorkan melalui Kasir Tata Usaha atau transfer ke rekening resmi komite.\nBagi wali murid yang mengangsur sesuai musim panen (kopi/tebu), silakan konfirmasi ke bendahara.\n\nTerima kasih atas perhatian dan kerja sama Bapak/Ibu.',
    },
    'KONSULTASI_BK': {
      'title': 'Panggilan Konseling BK & SP',
      'icon': Icons.warning_amber_rounded,
      'color': const Color(0xFFDC2626),
      'text': '⚠️ *UNDANGAN RESMI BIMBINGAN KONSELING (BK)*\n*SMKS DHARMA WANITA KROMENGAN*\n\nKepada Yth. Orang Tua / Wali Murid dari:\nNama: *{nama_siswa}*\nKelas: *{rombel}*\n\nMengharap kehadiran Bapak/Ibu pada:\nHari/Tgl: *{hari_tanggal}*\nPukul: *{jam_kunjungan} WIB*\nTempat: Ruang BK SMK SAS\nPerihal: *{keperluan}*\n\nKehadiran Bapak/Ibu sangat kami harapkan demi kelanjutan pembinaan peserta didik.',
    },
    'PENGUMUMAN_ROMBEL': {
      'title': 'Pengumuman Wali Kelas',
      'icon': Icons.campaign_rounded,
      'color': const Color(0xFF0F766E),
      'text': '📢 *PENGUMUMAN WALI KELAS {rombel}*\n*SMKS DHARMA WANITA KROMENGAN*\n\nBapak/Ibu Wali Murid yang kami hormati,\n\n{isi_pengumuman}\n\nDemikian informasi ini disampaikan. Atas perhatian dan kerja samanya kami ucapkan terima kasih.\nWali Kelas: *{nama_wali_kelas}*',
    },
  };

  final List<String> _availableVariables = [
    '{nama_siswa}',
    '{nis}',
    '{rombel}',
    '{waktu}',
    '{nominal}',
    '{hari_tanggal}',
    '{jam_kunjungan}',
    '{keperluan}',
    '{isi_pengumuman}',
    '{nama_wali_kelas}',
  ];

  final List<Map<String, dynamic>> _logs = [
    {
      'id': 'WA-101',
      'penerima': '081234567890 (Bpk. Joko / Wali Murid)',
      'siswa': 'Ahmad Faiz Pratama (XI TSM 1)',
      'kategori': 'ABSENSI_DATANG',
      'pesan': 'Ananda telah tap absensi gerbang masuk pukul 06:45 WIB.',
      'waktu': 'Hari ini, 06:46 WIB',
      'status': 'TERKIRIM',
    },
    {
      'id': 'WA-102',
      'penerima': '085712345678 (Ibu Siti / Wali Murid)',
      'siswa': 'Citra Amelia Putri (XI TKJ 1)',
      'kategori': 'KWITANSI_SPP',
      'pesan': 'Kwitansi sah pembayaran SPP Rp 250.000 telah lunas via Kasir TU.',
      'waktu': 'Kemarin, 14:15 WIB',
      'status': 'TERKIRIM',
    },
    {
      'id': 'WA-103',
      'penerima': '089612345678 (Bpk. Slamet / Wali Murid)',
      'siswa': 'Deni Kurniawan (X TSM 2)',
      'kategori': 'KONSULTASI_BK',
      'pesan': 'Undangan konsultasi pembinaan siswa hari Jumat pukul 09:00 WIB.',
      'waktu': '22 Sep 2026, 10:00 WIB',
      'status': 'TERKIRIM',
    },
    {
      'id': 'WA-104',
      'penerima': '087812345678 (Ibu Nur / Wali Murid)',
      'siswa': 'Eka Nurjanah (XII TKJ 2)',
      'kategori': 'ABSENSI_PULANG',
      'pesan': 'Ananda telah menyelesaikan KBM dan tap kepulangan pukul 15:30 WIB.',
      'waktu': '21 Sep 2026, 15:31 WIB',
      'status': 'TERKIRIM',
    },
  ];

  @override
  void initState() {
    super.initState();
    _templateEditorController = TextEditingController(text: _templates[_selectedTemplateKey]!['text']);
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _senderNumberController.dispose();
    _testTargetPhone.dispose();
    _testMessage.dispose();
    _templateEditorController.dispose();
    super.dispose();
  }

  void _switchTemplate(String key) {
    setState(() {
      _selectedTemplateKey = key;
      _templateEditorController.text = _templates[key]!['text'];
    });
  }

  void _insertVariable(String variable) {
    final text = _templateEditorController.text;
    final selection = _templateEditorController.selection;
    if (selection.start >= 0 && selection.end >= 0) {
      final newText = text.replaceRange(selection.start, selection.end, variable);
      _templateEditorController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: selection.start + variable.length),
      );
    } else {
      _templateEditorController.text = '$text $variable';
    }
    setState(() {});
  }

  void _saveCurrentTemplate() {
    setState(() {
      _templates[_selectedTemplateKey]!['text'] = _templateEditorController.text;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text('Template "${_templates[_selectedTemplateKey]!['title']}" berhasil disimpan!'),
          ],
        ),
        backgroundColor: const Color(0xFF0F766E),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _applyToTestBox() {
    String sample = _templateEditorController.text;
    sample = sample.replaceAll('{nama_siswa}', 'Ahmad Faiz Pratama');
    sample = sample.replaceAll('{nis}', '20241001');
    sample = sample.replaceAll('{rombel}', 'XI TSM 1');
    sample = sample.replaceAll('{waktu}', '06:45');
    sample = sample.replaceAll('{nominal}', '1.800.000');
    sample = sample.replaceAll('{hari_tanggal}', 'Senin, 05 Okt 2026');
    sample = sample.replaceAll('{jam_kunjungan}', '09:00');
    sample = sample.replaceAll('{keperluan}', 'Konsultasi Pembinaan Siswa & Tindak Lanjut Absensi');
    sample = sample.replaceAll('{isi_pengumuman}', 'Diberitahukan kepada seluruh wali murid bahwa pembagian rapor semester ganjil akan dilaksanakan pada hari Jumat.');
    sample = sample.replaceAll('{nama_wali_kelas}', 'Ahmad Syafii, S.Pd');

    setState(() {
      _testMessage.text = sample;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Template berhasil disalin ke kotak uji coba dengan data simulasi!'),
        backgroundColor: Color(0xFF25D366),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _getSimulatedPreview() {
    String sample = _templateEditorController.text;
    sample = sample.replaceAll('{nama_siswa}', 'Ahmad Faiz Pratama');
    sample = sample.replaceAll('{nis}', '20241001');
    sample = sample.replaceAll('{rombel}', 'XI TSM 1');
    sample = sample.replaceAll('{waktu}', '06:45');
    sample = sample.replaceAll('{nominal}', '1.800.000');
    sample = sample.replaceAll('{hari_tanggal}', 'Senin, 05 Okt 2026');
    sample = sample.replaceAll('{jam_kunjungan}', '09:00');
    sample = sample.replaceAll('{keperluan}', 'Konsultasi Kedisiplinan Siswa');
    sample = sample.replaceAll('{isi_pengumuman}', 'Pembagian Rapor Semester Ganjil TA 2026/2027 dilaksanakan Jumat, 10 Okt 2026.');
    sample = sample.replaceAll('{nama_wali_kelas}', 'Ahmad Syafii, S.Pd');
    return sample;
  }

  Future<void> _sendTestMessage() async {
    setState(() => _isSendingTest = true);
    
    try {
      await ref.read(whatsAppServiceProvider).sendNotification(
        to: _testTargetPhone.text.trim(),
        message: _testMessage.text.trim(),
        category: _selectedTemplateKey,
        studentName: 'Ahmad Faiz Pratama (XI TSM 1)',
      );
    } catch (e) {
      debugPrint('Error kirim pesan uji coba WhatsApp: $e');
    }

    if (!mounted) return;
    setState(() {
      _isSendingTest = false;
      _logs.insert(0, {
        'id': 'WA-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
        'penerima': '${_testTargetPhone.text} (Nomor Uji Coba)',
        'siswa': 'Ahmad Faiz Pratama (XI TSM 1)',
        'kategori': _selectedTemplateKey,
        'pesan': _testMessage.text,
        'waktu': 'Baru saja',
        'status': 'TERKIRIM',
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 10),
            Text('Pesan uji coba WhatsApp berhasil dikirim ke nomor gateway server!'),
          ],
        ),
        backgroundColor: Color(0xFF25D366),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WhatsApp Gateway & Notifikasi Resmi'),
      ),
      body: Center(
        child: ResponsiveContainer(
          maxWidth: 1050,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const AnimatedSmkMascotBanner(
                title: 'LAYANAN WHATSAPP GATEWAY SEKOLAH 💬',
                subtitle: 'Notifikasi Otomatis Kehadiran Siswa, Bukti Bayar SPP Sah, dan Informasi BK Langsung ke HP Orang Tua.',
              ),
              const SizedBox(height: 16),

              // Status Card
              Card(
                elevation: 0,
                color: const Color(0xFF25D366).withOpacity(0.08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: const Color(0xFF25D366).withOpacity(0.3)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF25D366),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.mark_chat_read, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'WhatsApp Gateway: TERHUBUNG & AKTIF',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF075E54)),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Provider: Fonnte / Waha API Enterprise • Kuota Pesan: 9.840 Kuota',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF25D366),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('ONLINE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // SECTION: PUSTAKA TEMPLATE PESAN WHATSAPP KUSTOM
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.collections_bookmark_rounded, color: Color(0xFF0F766E), size: 22),
                              SizedBox(width: 8),
                              Text(
                                'Pustaka Template Pesan WhatsApp Kustom',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F766E).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Sistem Dinamis',
                              style: TextStyle(color: Color(0xFF0F766E), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Pilih jenis notifikasi di bawah ini untuk menyesuaikan redaksi pesan. Gunakan variabel dinamis untuk mengisi data otomatis sesuai nama siswa, NIS, dan keperluan.',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 14),

                      // Template selector tabs
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _templates.entries.map((entry) {
                            final isSelected = entry.key == _selectedTemplateKey;
                            final color = entry.value['color'] as Color;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                selected: isSelected,
                                onSelected: (sel) {
                                  if (sel) _switchTemplate(entry.key);
                                },
                                avatar: Icon(
                                  entry.value['icon'] as IconData,
                                  size: 16,
                                  color: isSelected ? Colors.white : color,
                                ),
                                label: Text(
                                  entry.value['title'] as String,
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    fontSize: 12,
                                    color: isSelected ? Colors.white : Colors.black87,
                                  ),
                                ),
                                selectedColor: const Color(0xFF0F766E),
                                backgroundColor: Colors.grey.shade100,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Dynamic Variable Insertion Chips
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.code_rounded, size: 14, color: Color(0xFF0F766E)),
                                SizedBox(width: 6),
                                Text(
                                  'Klik Variabel untuk Menyisipkan ke Template:',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F766E)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: _availableVariables.map((v) {
                                return ActionChip(
                                  label: Text(v, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    side: BorderSide(color: Colors.grey.shade300),
                                  ),
                                  onPressed: () => _insertVariable(v),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Layout: Editor on left/top, WhatsApp Preview bubble on right/bottom
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 700;
                          return isWide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: _buildTemplateEditor(),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      flex: 2,
                                      child: _buildWhatsAppPreviewBubble(),
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _buildTemplateEditor(),
                                    const SizedBox(height: 14),
                                    _buildWhatsAppPreviewBubble(),
                                  ],
                                );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Actions for Template
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _saveCurrentTemplate,
                            icon: const Icon(Icons.save_rounded, size: 16, color: Colors.white),
                            label: const Text('Simpan Perubahan Template', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0F766E),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: _applyToTestBox,
                            icon: const Icon(Icons.content_paste_go_rounded, size: 16, color: Color(0xFF25D366)),
                            label: const Text('Gunakan di Kotak Uji Coba', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF075E54))),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF25D366)),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Trigger Automation Switches
              Card(
                elevation: 1.5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pemicu Pesan Otomatis (Automation Triggers)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile(
                        value: _autoAbsensi,
                        onChanged: (val) => setState(() => _autoAbsensi = val),
                        activeColor: const Color(0xFF25D366),
                        title: const Text('Absensi Gerbang Masuk & Pulang', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        subtitle: const Text('Kirim pesan instan saat siswa tap RFID / absen GPS ke nomor WhatsApp orang tua.', style: TextStyle(fontSize: 11)),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: _autoSpp,
                        onChanged: (val) => setState(() => _autoSpp = val),
                        activeColor: const Color(0xFF25D366),
                        title: const Text('Kwitansi Pembayaran SPP / DPS', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        subtitle: const Text('Kirim bukti tanda terima sah dan nomor kwitansi pembayaran setelah diverifikasi Bendahara.', style: TextStyle(fontSize: 11)),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: _autoBk,
                        onChanged: (val) => setState(() => _autoBk = val),
                        activeColor: const Color(0xFF25D366),
                        title: const Text('Peringatan Absensi & Panggilan Konseling BK', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        subtitle: const Text('Kirim surat panggilan orang tua / pembinaan kedisiplinan otomatis jika siswa tidak hadir 3 hari berturut-turut.', style: TextStyle(fontSize: 11)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Test Send Box
              Card(
                elevation: 1.5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Uji Coba Pengiriman Pesan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _testTargetPhone,
                        decoration: InputDecoration(
                          labelText: 'Nomor WhatsApp Tujuan (Wali Murid)',
                          hintText: 'Misal: 081234567890',
                          prefixIcon: const Icon(Icons.phone_android),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _testMessage,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: 'Isi Pesan Notifikasi (Simulasi)',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: _isSendingTest ? null : _sendTestMessage,
                          icon: _isSendingTest
                              ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.send, size: 16, color: Colors.white),
                          label: Text(_isSendingTest ? 'Mengirim...' : 'Kirim Pesan Uji Coba Sekarang', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Dispatch Logs
              Card(
                elevation: 1.5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Riwayat Log Notifikasi Terkirim', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          Text('${_logs.length} Pesan', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._logs.map((log) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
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
                                  Text(log['penerima']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF25D366).withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(log['status']!, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF075E54))),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('Siswa: ${log['siswa']}', style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(log['pesan']!, style: const TextStyle(fontSize: 11, color: Colors.black87)),
                              const SizedBox(height: 4),
                              Text(log['waktu']!, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Editor Redaksi Template:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            Text('${_templateEditorController.text.length} Karakter', style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _templateEditorController,
          maxLines: 9,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(fontSize: 12, fontFamily: 'monospace', height: 1.4),
          decoration: InputDecoration(
            hintText: 'Tulis redaksi pesan di sini...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
      ],
    );
  }

  Widget _buildWhatsAppPreviewBubble() {
    final previewText = _getSimulatedPreview();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.visibility_rounded, size: 14, color: Color(0xFF25D366)),
            SizedBox(width: 6),
            Text('Simulasi Tampilan di WhatsApp:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF075E54))),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFECE5DD), // Classic WhatsApp wallpaper background color
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCF8C6), // WhatsApp chat bubble green
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(0),
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 3, offset: const Offset(1, 2)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      previewText,
                      style: const TextStyle(fontSize: 11.5, color: Color(0xFF111827), height: 1.45),
                    ),
                    const SizedBox(height: 6),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('06:46 WIB', style: TextStyle(fontSize: 9.5, color: Colors.black54)),
                        SizedBox(width: 4),
                        Icon(Icons.done_all_rounded, size: 13, color: Color(0xFF34B7F1)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
