import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/animated_smk_mascot.dart';

class HardwareHubScreen extends ConsumerStatefulWidget {
  const HardwareHubScreen({super.key});

  @override
  ConsumerState<HardwareHubScreen> createState() => _HardwareHubScreenState();
}

class _HardwareHubScreenState extends ConsumerState<HardwareHubScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // RFID State
  String _rfidReaderType = 'USB_HID';
  bool _isListeningRfid = true;
  String _lastScannedUid = 'E2 80 68 31';
  String _lastScannedStudent = 'Ahmad Faiz Pratama (XI TSM 1)';
  String _scanTimestamp = 'Hari ini, 06:45:12 WIB';

  // Printer State
  String _paperSize = '58mm';
  bool _autoPrintSpp = true;
  bool _autoPrintKantin = true;
  String _selectedPrinter = 'EP-5802AI (Printer Kasir Kantin / Bluetooth)';

  final List<String> _availablePrinters = [
    'EP-5802AI (Printer Kasir Kantin / Bluetooth)',
    'RPP-02N (Printer Kwitansi TU / Bluetooth)',
    'POS-80C (Printer SPK Bengkel / USB)',
    'ZJ-5890K (Printer Cetak Barcode / USB)',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _testPrint() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.print, color: AppColors.primary),
            SizedBox(width: 10),
            Text('Pratinjau Struk Thermal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Container(
          width: 320,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('SMK SAS TECHNO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const Text('Jl. Pendidikan No. 45 • Telp: 021-778899', style: TextStyle(fontSize: 10, color: Colors.grey)),
              const Divider(thickness: 1),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Kuitansi:', style: TextStyle(fontSize: 11)),
                  Text('KW-2026-092401', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Siswa:', style: TextStyle(fontSize: 11)),
                  Text('Ahmad Faiz Pratama', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Kelas:', style: TextStyle(fontSize: 11)),
                  Text('XI TSM 1', style: TextStyle(fontSize: 11)),
                ],
              ),
              const Divider(thickness: 1),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('SPP Tahunan (Cicilan 1):', style: TextStyle(fontSize: 11)),
                  Text('Rp 250.000', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
              const Divider(thickness: 1),
              const Text('STATUS: LUNAS / TERVERIFIKASI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.success)),
              const SizedBox(height: 8),
              const Text('Terima kasih atas pembayaran tepat waktu.', style: TextStyle(fontSize: 9, fontStyle: FontStyle.italic)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              final htmlReceipt = '''
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"><title>Test Print Thermal $_paperSize</title>
<style>body{font-family:monospace;width:${_paperSize == '80mm' ? '80mm' : '58mm'};margin:10px auto;font-size:12px;}h3,p{margin:4px 0;text-align:center;}hr{border:none;border-top:1px dashed #000;}</style>
</head>
<body onload="window.print()">
<h3>SMKS DHARMA WANITA KROMENGAN</h3>
<p>Jl. Nailun Selatan No. 22, Malang</p>
<hr/>
<p style="text-align:left">Printer: $_selectedPrinter</p>
<p style="text-align:left">Ukuran : $_paperSize</p>
<p style="text-align:left">Item   : SPP Tahunan (Cicilan 1)</p>
<p style="text-align:left">Nominal: <b>Rp 250.000</b></p>
<hr/>
<p>STATUS: LUNAS / TERVERIFIKASI</p>
<p>Terima kasih atas pembayaran tepat waktu.</p>
</body></html>
''';
              final dataUri = Uri.dataFromString(htmlReceipt, mimeType: 'text/html', encoding: utf8);
              try {
                await launchUrl(dataUri, webOnlyWindowName: '_blank');
              } catch (e) {
                debugPrint('Print thermal preview error: $e');
              }
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Jendela cetak struk thermal ($_paperSize) dibuka!'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            icon: const Icon(Icons.print, size: 16, color: Colors.white),
            label: const Text('Cetak Sekarang', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hardware Hub (RFID & Thermal Printer)'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.contactless_outlined), text: 'Scanner RFID / NFC'),
            Tab(icon: Icon(Icons.print_outlined), text: 'Printer Kasir Thermal'),
          ],
        ),
      ),
      body: Center(
        child: ResponsiveContainer(
          maxWidth: 950,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildRfidTab(),
              _buildPrinterTab(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRfidTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const AnimatedSmkMascotBanner(
          title: 'INTEGRASI KARTU PINTAR RFID & NFC 🪪',
          subtitle: 'Pengaturan Mesin Pembaca Kartu Siswa di Pos Gerbang Satpam, Perpustakaan, dan Kasir Kantin.',
        ),
        const SizedBox(height: 16),

        Card(
          elevation: 1.5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Status Pembaca Kartu Fisik', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _isListeningRfid ? AppColors.success.withOpacity(0.12) : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _isListeningRfid ? 'AKTIF & SIAGA' : 'NONAKTIF',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _isListeningRfid ? AppColors.success : Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const Text('Tipe Koneksi Perangkat:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('USB HID Keyboard Wedge (Laptop/PC)', style: TextStyle(fontSize: 12)),
                        value: 'USB_HID',
                        groupValue: _rfidReaderType,
                        onChanged: (val) => setState(() => _rfidReaderType = val!),
                        dense: true,
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Built-in NFC Chip (HP Android)', style: TextStyle(fontSize: 12)),
                        value: 'NFC_MOBILE',
                        groupValue: _rfidReaderType,
                        onChanged: (val) => setState(() => _rfidReaderType = val!),
                        dense: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Card Last Tap Result Box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.nfc, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('UID Kartu Terakhir: $_lastScannedUid', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                            const SizedBox(height: 2),
                            Text('Pemilik: $_lastScannedStudent', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text('Waktu Tap: $_scanTimestamp', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _lastScannedUid = 'F3 A1 99 44';
                            _lastScannedStudent = 'Citra Amelia Putri (XI TKJ 1)';
                            _scanTimestamp = 'Baru saja';
                          });
                        },
                        child: const Text('Simulasi Tap', style: TextStyle(fontSize: 11)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrinterTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const AnimatedSmkMascotBanner(
          title: 'PRINTER THERMAL KASIR & SPK 🖨️',
          subtitle: 'Koneksi Printer Bluetooth & USB untuk Cetak Struk Belanja Kantin, Kwitansi SPP, dan SPK Bengkel.',
        ),
        const SizedBox(height: 16),

        Card(
          elevation: 1.5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pilih Perangkat Printer Thermal Terhubung', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedPrinter,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.bluetooth),
                  ),
                  items: _availablePrinters.map((p) {
                    return DropdownMenuItem(value: p, child: Text(p, style: const TextStyle(fontSize: 12)));
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedPrinter = val!),
                ),
                const SizedBox(height: 14),

                const Text('Ukuran Lebar Kertas Struk:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('58 mm (Printer Saku / Standar)'),
                      selected: _paperSize == '58mm',
                      onSelected: (val) => setState(() => _paperSize = '58mm'),
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('80 mm (Printer Desktop Kasir)'),
                      selected: _paperSize == '80mm',
                      onSelected: (val) => setState(() => _paperSize = '80mm'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const Divider(),
                SwitchListTile(
                  value: _autoPrintSpp,
                  onChanged: (val) => setState(() => _autoPrintSpp = val),
                  activeColor: AppColors.primary,
                  title: const Text('Otomatis Cetak Kwitansi SPP', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  subtitle: const Text('Cetak bukti pembayaran fisik otomatis setelah kasir TU memvalidasi setoran.', style: TextStyle(fontSize: 11)),
                ),
                SwitchListTile(
                  value: _autoPrintKantin,
                  onChanged: (val) => setState(() => _autoPrintKantin = val),
                  activeColor: AppColors.primary,
                  title: const Text('Otomatis Cetak Struk Belanja Kantin SAS Pay', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  subtitle: const Text('Cetak nota rincian makanan/minuman setelah siswa menempelkan kartu di stand kantin.', style: TextStyle(fontSize: 11)),
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _testPrint,
                    icon: const Icon(Icons.print, color: Colors.white),
                    label: const Text('Uji Cetak Struk Contoh (Test Print)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
