import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';

class EwalletScreen extends ConsumerStatefulWidget {
  const EwalletScreen({super.key});

  @override
  ConsumerState<EwalletScreen> createState() => _EwalletScreenState();
}

class _EwalletScreenState extends ConsumerState<EwalletScreen> {
  double _saldo = 150000;
  double _dailyLimit = 25000;
  double _todaySpent = 15000;
  bool _isLimitLockedByParent = true;
  bool _notifyParentWhatsapp = true;

  List<Map<String, dynamic>> _riwayatDemo = [
    {
      'id': 'w-01',
      'jenis': 'DEBIT',
      'judul': 'Pembayaran Kantin Bu Siti',
      'waktu': 'Hari ini, 09:45 WIB',
      'nominal': 15000.0,
      'metode': 'QR Code Scanner',
    },
    {
      'id': 'w-02',
      'jenis': 'KREDIT',
      'judul': 'Isi Ulang Saldo Virtual Account',
      'waktu': 'Kemarin, 14:20 WIB',
      'nominal': 100000.0,
      'metode': 'BCA Virtual Account',
    },
    {
      'id': 'w-03',
      'jenis': 'DEBIT',
      'judul': 'Koperasi Siswa (Buku Catatan & Pulpen)',
      'waktu': '22 Sep 2026, 11:15 WIB',
      'nominal': 22500.0,
      'metode': 'RFID Smart Card Tap',
    },
    {
      'id': 'w-04',
      'jenis': 'DEBIT',
      'judul': 'Kantin Jurusan TKJ (Minuman Es Teh)',
      'waktu': '21 Sep 2026, 12:30 WIB',
      'nominal': 5000.0,
      'metode': 'QR Code Scanner',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchSaldo();
  }

  Future<void> _fetchSaldo() async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/ewallet/saldo');
      if (res.data != null && res.data['data'] != null && mounted) {
        final data = res.data['data'];
        if (!mounted) return;
        setState(() {
          _saldo = (data['saldo'] as num).toDouble();
          if (data['riwayatTransaksi'] != null && (data['riwayatTransaksi'] as List).isNotEmpty) {
            _riwayatDemo = (data['riwayatTransaksi'] as List).map((t) => {
              'id': t['id'] ?? '',
              'jenis': t['jenis'] ?? 'DEBIT',
              'judul': t['keterangan'] ?? 'Transaksi E-Wallet',
              'waktu': t['createdAt'] != null ? t['createdAt'].toString().split('T').first : 'Hari ini',
              'nominal': (t['jumlah'] as num?)?.toDouble() ?? 0.0,
              'metode': t['referensiTipe'] ?? 'SAS Pay',
            }).toList();
          }
        });
      }
    } catch (_) {
      // Keep state
    }
  }

  Future<void> _handleRealPayment(double amount, String merchant) async {
    // Check daily spending limit protection
    if (_isLimitLockedByParent && (_todaySpent + amount) > _dailyLimit) {
      final sisaPlafon = _dailyLimit - _todaySpent;
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: const [
              Icon(Icons.shield_outlined, color: Colors.red),
              SizedBox(width: 8),
              Text('Proteksi Batas Jajan Harian', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            'Transaksi sebesar Rp ${amount.toStringAsFixed(0)} melebihi plafon harian siswa yang ditetapkan orang tua!\n\n'
            '• Plafon Harian: Rp ${_dailyLimit.toStringAsFixed(0)}\n'
            '• Terpakai Hari Ini: Rp ${_todaySpent.toStringAsFixed(0)}\n'
            '• Sisa Kuota Belanja: Rp ${sisaPlafon > 0 ? sisaPlafon.toStringAsFixed(0) : "0"}\n\n'
            'Lanjutkan dengan otorisasi khusus Wali Murid / Guru Piket?',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batalkan Transaksi')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800),
              child: const Text('Otorisasi Khusus & Bayar', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );

      if (proceed != true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transaksi ditolak oleh sistem proteksi jajan anak SAS Pay.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
    }

    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post('/ewallet/pay', data: {
        'nominal': amount,
        'merchant': merchant,
        'keterangan': 'Pembayaran QR Cashless di $merchant',
      });
      if (res.statusCode == 200 && res.data['success'] == true) {
        if (!mounted) return;
        setState(() {
          _todaySpent += amount;
        });
        await _fetchSaldo();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Pembayaran sebesar Rp ${amount.toStringAsFixed(0)} berhasil!${_notifyParentWhatsapp ? " Notifikasi WA terkirim ke Orang Tua." : ""}',
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res.data['message'] ?? 'Gagal memproses pembayaran'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Koneksi Gagal: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _handleRealTopUp(double amount) async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post('/ewallet/topup', data: {
        'nominal': amount,
        'metode': 'VIRTUAL_ACCOUNT_BCA',
      });
      if (res.statusCode == 200 && res.data['success'] == true) {
        await _fetchSaldo();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Top-up Rp ${amount.toStringAsFixed(0)} berhasil tercatat di database!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res.data['message'] ?? 'Top-up gagal'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Koneksi Gagal: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showDailyLimitDialog(BuildContext context) {
    double tempLimit = _dailyLimit;
    bool tempLocked = _isLimitLockedByParent;
    bool tempNotify = _notifyParentWhatsapp;
    final customCtrl = TextEditingController(text: tempLimit.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.security_outlined, color: AppColors.primaryNavy),
              SizedBox(width: 8),
              Expanded(
                child: Text('Pengaturan Plafon Jajan (Orang Tua)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Batasi pengeluaran harian kartu siswa di kantin & koperasi sekolah:',
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
                const SizedBox(height: 12),

                // Preset chips
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [15000, 20000, 25000, 50000, 100000].map((nominal) {
                    final isSel = tempLimit == nominal;
                    return ChoiceChip(
                      label: Text('Rp ${nominal ~/ 1000}rb'),
                      selected: isSel,
                      selectedColor: AppColors.accentEmerald.withOpacity(0.2),
                      onSelected: (_) {
                        setDlgState(() {
                          tempLimit = nominal.toDouble();
                          customCtrl.text = nominal.toString();
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: customCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nominal Plafon Harian (Rp)',
                    prefixText: 'Rp ',
                    isDense: true,
                  ),
                  onChanged: (val) {
                    final d = double.tryParse(val);
                    if (d != null) {
                      setDlgState(() => tempLimit = d);
                    }
                  },
                ),
                const SizedBox(height: 14),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: tempLocked,
                  title: const Text('Kunci Otomatis Jika Overlimit', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Tolak transaksi kantin jika jajan hari ini melebihi plafon', style: TextStyle(fontSize: 11)),
                  activeColor: AppColors.accentEmerald,
                  onChanged: (v) => setDlgState(() => tempLocked = v),
                ),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: tempNotify,
                  title: const Text('Notifikasi WhatsApp Orang Tua', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Kirim pesan WA otomatis setiap ada transaksi belanja siswa', style: TextStyle(fontSize: 11)),
                  activeColor: Colors.green,
                  onChanged: (v) => setDlgState(() => tempNotify = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _dailyLimit = tempLimit;
                  _isLimitLockedByParent = tempLocked;
                  _notifyParentWhatsapp = tempNotify;
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Plafon jajan siswa berhasil diperbarui menjadi Rp ${_dailyLimit.toStringAsFixed(0)}/hari!'),
                    backgroundColor: Colors.green.shade700,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
              child: const Text('Simpan Batasan', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sisaPlafon = _dailyLimit - _todaySpent;
    final spendingRatio = (_todaySpent / _dailyLimit).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: const Text(
          'Dompet Digital Cashless',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            tooltip: 'Atur Plafon Jajan Harian',
            icon: const Icon(Icons.security, color: Colors.white),
            onPressed: () => _showDailyLimitDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchSaldo,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Smart Card Cashless Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(50),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.contactless_rounded, color: AppColors.accentGold, size: 28),
                          SizedBox(width: 8),
                          Text(
                            'SAS PAY CASHLESS',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.shade900,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('TERVERIFIKASI', style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('TOTAL SALDO AKTIF', style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${_saldo.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('No. Kartu RFID: SAS-2024-8899', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      Text(
                        'Limit Jajan: Rp ${_dailyLimit.toStringAsFixed(0)}/hari',
                        style: const TextStyle(color: Colors.amberAccent, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Parental Control Daily Limit Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blue.shade100),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 3)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.shield, size: 18, color: Colors.blue.shade800),
                          const SizedBox(width: 6),
                          const Text(
                            'Plafon Jajan Harian (Parental Control)',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryNavy),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _isLimitLockedByParent ? Colors.green.shade50 : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _isLimitLockedByParent ? 'DIKUNCI WALI MURID' : 'BEBAS',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: _isLimitLockedByParent ? Colors.green.shade800 : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: spendingRatio,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        spendingRatio >= 0.9 ? Colors.red : (spendingRatio >= 0.7 ? Colors.orange : Colors.green),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Terpakai: Rp ${_todaySpent.toStringAsFixed(0)} / Rp ${_dailyLimit.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      Text(
                        'Sisa Kuota: Rp ${sisaPlafon > 0 ? sisaPlafon.toStringAsFixed(0) : "0"}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: sisaPlafon > 0 ? Colors.green.shade800 : Colors.red.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _notifyParentWhatsapp
                              ? '• Notifikasi otomatis aktif ke WhatsApp Wali Murid'
                              : '• Notifikasi WhatsApp dinonaktifkan',
                          style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showDailyLimitDialog(context),
                        icon: const Icon(Icons.tune, size: 14),
                        label: const Text('Atur Plafon', style: TextStyle(fontSize: 11)),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Action Quick Buttons: QR Pay, Top Up, Riwayat
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showQrModal(context),
                    icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                    label: const Text('Bayar QR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryNavy,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showTopUpDialog(context),
                    icon: const Icon(Icons.add_card, color: Colors.white),
                    label: const Text('Isi Saldo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentEmerald,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Riwayat Transaksi
            const Text(
              'Riwayat Transaksi Terbaru',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),

            ...List.generate(_riwayatDemo.length, (index) {
              final trx = _riwayatDemo[index];
              final isDebit = trx['jenis'] == 'DEBIT';

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 1,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: CircleAvatar(
                    backgroundColor: isDebit ? Colors.red.shade50 : Colors.green.shade50,
                    child: Icon(
                      isDebit ? Icons.shopping_bag_outlined : Icons.account_balance,
                      color: isDebit ? Colors.red : Colors.green,
                      size: 20,
                    ),
                  ),
                  title: Text(trx['judul'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text('${trx['waktu']} • ${trx['metode']}', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                  trailing: Text(
                    '${isDebit ? "-" : "+"}Rp ${(trx['nominal'] as double).toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isDebit ? Colors.red.shade800 : Colors.green.shade800,
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showQrModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Tunjukkan QR Ini ke Kasir Kantin', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            const Text('Kasir kantin / koperasi akan scan untuk pembayaran', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black12, width: 2),
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
              ),
              child: const Icon(Icons.qr_code_2_rounded, size: 180, color: AppColors.primaryNavy),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _handleRealPayment(15000, 'Kantin Sekolah SAS');
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
              child: const Text('Proses Pembayaran Kasir (Rp 15.000)', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showTopUpDialog(BuildContext context) {
    final nominalCtrl = TextEditingController(text: '50000');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Isi Ulang Saldo E-Wallet'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pilih Nominal Cepat:'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['20000', '50000', '100000'].map((amt) {
                return ActionChip(
                  label: Text('Rp ${int.parse(amt) ~/ 1000}k'),
                  onPressed: () => nominalCtrl.text = amt,
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nominalCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Nominal Isi Ulang (Rp)', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final amt = double.tryParse(nominalCtrl.text) ?? 50000;
              _handleRealTopUp(amt);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
            child: const Text('Konfirmasi Isi Saldo', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
