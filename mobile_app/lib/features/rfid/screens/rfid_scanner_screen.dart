import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../settings/services/whatsapp_service.dart';

class RfidScannerScreen extends ConsumerStatefulWidget {
  const RfidScannerScreen({super.key});

  @override
  ConsumerState<RfidScannerScreen> createState() => _RfidScannerScreenState();
}

class _RfidScannerScreenState extends ConsumerState<RfidScannerScreen> {
  final TextEditingController _uidController = TextEditingController();
  bool _isScanning = false;
  Map<String, dynamic>? _lastScannedUser;
  String _mode = 'MASUK'; // 'MASUK' atau 'PULANG'

  // Preset kartu untuk simulasi cepat & pengujian langsung tanpa kartu fisik
  final List<Map<String, String>> _sampleCards = [
    {'uid': 'SMK-SAS-RFID-01', 'name': 'Ahmad Fauzi (Siswa TBSM)', 'role': 'SISWA (X-TBSM 1) • Presensi & E-Wallet'},
    {'uid': 'SMK-SAS-RFID-02', 'name': 'Eko Wahyudi, S.Pd.', 'role': 'GURU / PENGAJAR • Presensi Datang/Pulang'},
    {'uid': 'SMK-SAS-RFID-03', 'name': 'Niken Wulandari, S.Psi.', 'role': 'GURU BK • Presensi Sekolah'},
    {'uid': 'SMK-DW-RFID-05', 'name': 'Pak Slamet (Satpam Gerbang)', 'role': 'SATPAM • Presensi Petugas'},
  ];

  @override
  void dispose() {
    _uidController.dispose();
    super.dispose();
  }

  Future<void> _handleScan(String uid) async {
    final cleanUid = uid.trim().toUpperCase();
    if (cleanUid.isEmpty) return;

    setState(() {
      _isScanning = true;
      _lastScannedUser = null;
    });

    try {
      final response = await ApiClient.dio.post(
        '/rfid/tap',
        data: {
          'uid': cleanUid,
          'lokasi': 'POS_GERBANG_UTAMA',
          'action': _mode,
        },
      );

      if (!mounted) return;
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        setState(() {
          _lastScannedUser = data;
        });

        final holder = data?['holder'];
        final studentName = holder?['nama'] ?? 'Pengguna';
        final statusKehadiran = data?['attendance']?['status'] ?? 'HADIR';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Presensi $_mode Berhasil: $studentName ($statusKehadiran)'),
                ),
              ],
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 3),
          ),
        );

        // Trigger WhatsApp Notification secara real
        if (holder != null) {
          final rombel = holder['siswa']?['rombel']?['nama'] ?? 'SMK Dharma Wanita';
          final now = DateTime.now();
          final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
          ref.read(whatsAppServiceProvider).notifyAbsensi(
            studentName: studentName,
            rombel: rombel,
            time: timeStr,
            isMasuk: _mode == 'MASUK',
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.data['message'] ?? 'Kartu RFID gagal diproses'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } on DioException catch (dioErr) {
      if (!mounted) return;
      final msg = dioErr.response?.data is Map && dioErr.response?.data['message'] != null
          ? dioErr.response!.data['message'].toString()
          : (dioErr.message ?? 'Gagal menghubungi server database RFID');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Presensi Database RFID: $msg'),
          backgroundColor: AppColors.error,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Presensi RFID: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pemindai Kartu RFID / NFC'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Mode Switcher (Masuk / Pulang)
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _mode = 'MASUK'),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _mode == 'MASUK' ? AppColors.success : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'GERBANG MASUK',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: _mode == 'MASUK' ? Colors.white : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _mode = 'PULANG'),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _mode == 'PULANG' ? AppColors.accent : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'GERBANG PULANG',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: _mode == 'PULANG' ? Colors.white : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // RFID Animated Scanner Circle
            Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.1),
                    AppColors.primary.withOpacity(0.02),
                  ],
                ),
                border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 2),
              ),
              child: Center(
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.contactless_rounded, color: Colors.white, size: 56),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              'Dekatkan Kartu RFID ke HP / Reader',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Mendukung kartu Mifare, NFC ISO 14443, dan Kartu Pelajar SAS',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),

            const SizedBox(height: 28),

            // Manual Input Form
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _uidController,
                    decoration: const InputDecoration(
                      hintText: 'Input UID Kartu Manual',
                      prefixIcon: Icon(Icons.credit_card),
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _isScanning
                      ? null
                      : () {
                          if (_uidController.text.isNotEmpty) {
                            _handleScan(_uidController.text);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  ),
                  child: const Text('Tap'),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Quick Preset Cards from Database
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Kartu RFID Terdaftar di Sistem:',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 10),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _sampleCards.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final card = _sampleCards[index];
                return InkWell(
                  onTap: () => _handleScan(card['uid']!),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.credit_card_rounded, color: AppColors.primary, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(card['name']!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                              Text('${card['role']} • UID: ${card['uid']}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Tap', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            // Scan Result Card Banner
            if (_lastScannedUser != null) ...[
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.success, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.success.withOpacity(0.12),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_lastScannedUser!['holder']['nama']}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                              Text(
                                'Role: ${_lastScannedUser!['holder']['role']} • UID: ${_lastScannedUser!['card']['uid']}',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Aksi: $_mode (POS GERBANG)',
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.success),
                        ),
                        Text(
                          'Saldo: Rp ${_lastScannedUser!['holder']['ewallet']?['saldo'] ?? 0}',
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.accent),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF25D366).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.mark_chat_read, color: Color(0xFF075E54), size: 16),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Notifikasi WhatsApp otomatis terkirim ke Wali Murid (081234567890)',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF075E54)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
