import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/responsive_layout.dart';

class KantinScreen extends ConsumerStatefulWidget {
  const KantinScreen({super.key});

  @override
  ConsumerState<KantinScreen> createState() => _KantinScreenState();
}

class _KantinScreenState extends ConsumerState<KantinScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;

  List<Map<String, dynamic>> _standList = [
    {
      'id': 'kantin-01',
      'nama': 'Stand 01 - Dapur Bu Siti (Nasi & Lauk)',
      'lokasi': 'Kantin Utama Sayap Barat',
      'pengelola': 'Ibu Siti Khodijah',
      'status': 'BUKA',
      'higienitas': 'Sertifikat Halal & Uji Higiene A',
      'rating': 4.9,
    },
    {
      'id': 'kantin-02',
      'nama': 'Stand 02 - Pojok Sehat & Jus Buah Alami',
      'lokasi': 'Kantin Utama No. 02',
      'pengelola': 'Pak Rudianto',
      'status': 'BUKA',
      'higienitas': 'Bebas Pemanis Buatan & Higiene A',
      'rating': 4.8,
    },
    {
      'id': 'kantin-03',
      'nama': 'Stand 03 - TEFA Bakery & Pastry SMK SAS',
      'lokasi': 'Kantin Utama No. 03 (TEFA Tata Boga)',
      'pengelola': 'Teaching Factory Jurusan',
      'status': 'BUKA',
      'higienitas': 'Produksi Siswa & Uji Higiene A',
      'rating': 5.0,
    },
  ];

  List<Map<String, dynamic>> _menuList = [
    {
      'id': 'menu-01',
      'kantinId': 'kantin-01',
      'nama': 'Nasi Soto Ayam Kampung + Telur',
      'stand': 'Stand 01 - Dapur Bu Siti',
      'harga': 12000,
      'kalori': '380 kcal',
      'kategori': 'Makanan Utama',
      'stok': 25,
      'isAvailable': true,
    },
    {
      'id': 'menu-02',
      'kantinId': 'kantin-01',
      'nama': 'Nasi Pecel Madiun + Tempe Bacem',
      'stand': 'Stand 01 - Dapur Bu Siti',
      'harga': 10000,
      'kalori': '320 kcal',
      'kategori': 'Makanan Utama',
      'stok': 0,
      'isAvailable': false,
    },
    {
      'id': 'menu-03',
      'kantinId': 'kantin-02',
      'nama': 'Jus Alpukat Asli Gula Aren',
      'stand': 'Stand 02 - Pojok Sehat',
      'harga': 8000,
      'kalori': '190 kcal',
      'kategori': 'Minuman Sehat',
      'stok': 40,
      'isAvailable': true,
    },
    {
      'id': 'menu-04',
      'kantinId': 'kantin-02',
      'nama': 'Jus Jeruk Peras Segar',
      'stand': 'Stand 02 - Pojok Sehat',
      'harga': 6000,
      'kalori': '110 kcal',
      'kategori': 'Minuman Sehat',
      'stok': 50,
      'isAvailable': true,
    },
    {
      'id': 'menu-05',
      'kantinId': 'kantin-03',
      'nama': 'Roti Gandum Pisang Cokelat TEFA',
      'stand': 'Stand 03 - Bakery TEFA',
      'harga': 7000,
      'kalori': '210 kcal',
      'kategori': 'Snack Bergizi',
      'stok': 35,
      'isAvailable': true,
    },
    {
      'id': 'menu-06',
      'kantinId': 'kantin-01',
      'nama': 'Ayam Geprek Sambal Bawang Vokasi',
      'stand': 'Stand 01 - Dapur Bu Siti',
      'harga': 13000,
      'kalori': '420 kcal',
      'kategori': 'Makanan Utama',
      'stok': 0,
      'isAvailable': false,
    },
  ];

  bool _isSellerMode = false;
  String _selectedKategori = 'Semua';

  List<Map<String, dynamic>> _pesananList = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchKantinData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchKantinData() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/kantin');
      if (res.data != null && res.data['data'] != null) {
        final data = res.data['data'];
        
        // Stands
        if (data['stands'] is List && (data['stands'] as List).isNotEmpty) {
          final stands = data['stands'] as List;
          _standList = stands.map<Map<String, dynamic>>((s) => {
            'id': s['id']?.toString() ?? '',
            'nama': s['nama']?.toString() ?? '',
            'lokasi': 'Kantin Utama SMK SAS',
            'pengelola': s['pemilik']?.toString() ?? 'Pengelola Kantin',
            'status': s['isActive'] == true ? 'BUKA' : 'TUTUP',
            'higienitas': 'Sertifikasi Higiene & Halal Grade A',
            'rating': 4.9,
          }).toList();
        }

        // Menu
        if (data['menuSehat'] is List && (data['menuSehat'] as List).isNotEmpty) {
          final menus = data['menuSehat'] as List;
          _menuList = menus.map<Map<String, dynamic>>((m) => {
            'id': m['id']?.toString() ?? '',
            'kantinId': m['kantinId']?.toString() ?? 'kantin-01',
            'nama': m['nama']?.toString() ?? '',
            'stand': 'Stand Kantin SAS',
            'harga': (m['harga'] as num?)?.toInt() ?? 10000,
            'kalori': '${m['kalori'] ?? 250} kcal',
            'kategori': m['kategori']?.toString() ?? 'Menu Sehat',
            'stok': m['stok'] ?? 20,
            'isAvailable': m['isAvailable'] ?? ((m['stok'] ?? 0) > 0),
          }).toList();
        }

        // Pesanan Saya
        if (data['pesananSaya'] is List) {
          final orders = data['pesananSaya'] as List;
          _pesananList = orders.map<Map<String, dynamic>>((o) {
            final items = o['items'] as List? ?? [];
            final itemNames = items.map((i) => i['menu']?['nama'] ?? 'Item').join(', ');
            return {
              'nomor': 'KTN-${o['id']?.toString().substring(0, 6).toUpperCase()}',
              'menu': itemNames.isNotEmpty ? itemNames : 'Menu Kantin',
              'total': (o['totalHarga'] as num?)?.toInt() ?? 0,
              'waktu': o['createdAt'] != null ? '${o['createdAt'].toString().substring(11, 16)} WIB' : 'Hari ini',
              'metode': o['metodeBayar']?.toString() ?? 'E-WALLET',
              'status': o['status']?.toString() ?? 'SELESAI',
            };
          }).toList();
        }
      }
    } catch (e) {
      debugPrint('Error fetching kantin data: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pesanMenu(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pesan ${item['nama']}?'),
        content: Text(
          'Total Biaya: Rp ${item['harga']}\n'
          'Metode Pembayaran: SAS-Pay E-Wallet\n\n'
          'Pesanan akan diproses otomatis oleh pihak kantin.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Konfirmasi & Bayar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final client = ref.read(apiClientProvider);
        await client.post('/kantin', data: {
          'kantinId': item['kantinId'] ?? 'kantin-01',
          'items': [
            {'menuId': item['id'], 'jumlah': 1}
          ],
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Pesanan "${item['nama']}" berhasil dibayar via E-Wallet!'),
              backgroundColor: AppColors.success,
            ),
          );
        }
        _fetchKantinData();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memesan: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  void _toggleAvailability(String menuId) {
    setState(() {
      final index = _menuList.indexWhere((m) => m['id'] == menuId);
      if (index != -1) {
        final current = _menuList[index]['isAvailable'] == true;
        _menuList[index]['isAvailable'] = !current;
        if (!_menuList[index]['isAvailable']) {
          _menuList[index]['stok'] = 0;
        } else if ((_menuList[index]['stok'] as num? ?? 0) <= 0) {
          _menuList[index]['stok'] = 20;
        }
        final nama = _menuList[index]['nama'];
        final statusText = _menuList[index]['isAvailable'] ? 'TERSEDIA' : 'HABIS (SOLD OUT)';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Menu "$nama" kini berstatus: $statusText'),
            backgroundColor: _menuList[index]['isAvailable'] ? Colors.green.shade700 : Colors.red.shade700,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  void _showTambahMenuDialog() {
    final namaCtrl = TextEditingController();
    final hargaCtrl = TextEditingController();
    final kaloriCtrl = TextEditingController(text: '250 kcal');
    String kategori = 'Makanan Utama';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: const [
              Icon(Icons.add_business_outlined, color: AppColors.primary),
              SizedBox(width: 8),
              Text('Tambah Menu Kantin Baru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Makanan / Minuman', hintText: 'Contoh: Nasi Rawon Daging'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: hargaCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Harga (Rp)', hintText: 'Contoh: 12000'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: kategori,
                  decoration: const InputDecoration(labelText: 'Kategori Menu'),
                  items: ['Makanan Utama', 'Minuman Sehat', 'Snack Bergizi'].map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                  onChanged: (v) => setDlgState(() => kategori = v ?? 'Makanan Utama'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: kaloriCtrl,
                  decoration: const InputDecoration(labelText: 'Informasi Gizi / Kalori', hintText: 'Contoh: 320 kcal'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                if (namaCtrl.text.trim().isEmpty) return;
                setState(() {
                  _menuList.insert(0, {
                    'id': 'menu-${DateTime.now().millisecondsSinceEpoch}',
                    'kantinId': 'kantin-01',
                    'nama': namaCtrl.text.trim(),
                    'stand': 'Stand 01 - Dapur Bu Siti',
                    'harga': int.tryParse(hargaCtrl.text.trim()) ?? 10000,
                    'kalori': kaloriCtrl.text.trim(),
                    'kategori': kategori,
                    'stok': 25,
                    'isAvailable': true,
                  });
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Menu "${namaCtrl.text}" berhasil ditambahkan!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Simpan Menu', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kantin Sehat Digital & Cashless'),
        actions: [
          IconButton(
            tooltip: _isSellerMode ? 'Keluar Mode Pedagang' : 'Mode Pedagang (Kelola Stok)',
            icon: Icon(
              _isSellerMode ? Icons.admin_panel_settings : Icons.store_mall_directory_outlined,
              color: _isSellerMode ? Colors.amberAccent : null,
            ),
            onPressed: () {
              setState(() => _isSellerMode = !_isSellerMode);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_isSellerMode
                      ? 'Mode Pengelola Kantin Aktif: Anda dapat mengubah status menu TERSEDIA / HABIS langsung.'
                      : 'Mode Pembeli / Siswa Aktif.'),
                  backgroundColor: _isSellerMode ? Colors.amber.shade900 : AppColors.primary,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          if (_isSellerMode)
            IconButton(
              tooltip: 'Tambah Menu Baru',
              icon: const Icon(Icons.add_circle_outline),
              onPressed: _showTambahMenuDialog,
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchKantinData,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.restaurant_menu_outlined), text: 'Menu Makanan'),
            Tab(icon: Icon(Icons.storefront_outlined), text: 'Stand Kantin'),
            Tab(icon: Icon(Icons.receipt_long_outlined), text: 'Pesanan Saya'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                Center(child: ResponsiveContainer(maxWidth: 1080, child: _buildMenuTab())),
                Center(child: ResponsiveContainer(maxWidth: 1080, child: _buildStandTab())),
                Center(child: ResponsiveContainer(maxWidth: 1080, child: _buildPesananTab())),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mesin Tap RFID Kantin siap menerima kartu pelajar SAS!'),
              backgroundColor: AppColors.primary,
            ),
          );
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.contactless_outlined, color: Colors.white),
        label: const Text('Bayar Tap RFID', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildMenuTab() {
    final filtered = _menuList.where((m) {
      if (_selectedKategori == 'Semua') return true;
      return m['kategori'] == _selectedKategori;
    }).toList();

    return Column(
      children: [
        if (_isSellerMode)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.amber.shade100,
            child: Row(
              children: [
                Icon(Icons.touch_app, size: 18, color: Colors.amber.shade900),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mode Pedagang: Geser toggle pada kartu menu untuk mengubah status TERSEDIA / HABIS seketika.',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber.shade900),
                  ),
                ),
                TextButton.icon(
                  onPressed: _showTambahMenuDialog,
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text('Menu Baru', style: TextStyle(fontSize: 11)),
                  style: TextButton.styleFrom(foregroundColor: Colors.amber.shade900),
                )
              ],
            ),
          ),
        // Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: ['Semua', 'Makanan Utama', 'Minuman Sehat', 'Snack Bergizi'].map((cat) {
              final isSel = _selectedKategori == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(cat),
                  selected: isSel,
                  onSelected: (_) => setState(() => _selectedKategori = cat),
                  selectedColor: AppColors.primary.withOpacity(0.18),
                  checkmarkColor: AppColors.primary,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                    color: isSel ? AppColors.primary : Colors.black87,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final item = filtered[index];
              final isAvail = item['isAvailable'] == true;

              return Card(
                elevation: isAvail ? 1.5 : 0.8,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: isAvail ? Colors.transparent : Colors.red.shade200,
                    width: isAvail ? 0 : 1,
                  ),
                ),
                color: isAvail ? Colors.white : Colors.grey.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 55,
                            height: 55,
                            decoration: BoxDecoration(
                              color: isAvail ? Colors.orange.withOpacity(0.12) : Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.fastfood,
                                color: isAvail ? Colors.orange : Colors.grey.shade600,
                                size: 28,
                              ),
                            ),
                          ),
                          if (!isAvail)
                            Container(
                              width: 55,
                              height: 55,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                child: Icon(Icons.block, color: Colors.white, size: 24),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item['nama'] as String,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      decoration: isAvail ? null : TextDecoration.lineThrough,
                                      color: isAvail ? Colors.black87 : Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                                if (!isAvail)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade100,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'HABIS / SOLD OUT',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.red.shade800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item['stand'] as String,
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    item['kalori'] as String,
                                    style: const TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isAvail ? 'Sisa: ${item['stok']}' : 'Stok: 0',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isAvail ? Colors.black54 : Colors.red.shade700,
                                    fontWeight: isAvail ? FontWeight.normal : FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Rp ${item['harga']}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: isAvail ? AppColors.primary : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (_isSellerMode)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  isAvail ? 'Aktif' : 'Habis',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isAvail ? Colors.green.shade700 : Colors.red.shade700,
                                  ),
                                ),
                                Switch(
                                  value: isAvail,
                                  activeColor: Colors.green,
                                  inactiveThumbColor: Colors.red,
                                  inactiveTrackColor: Colors.red.shade100,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  onChanged: (_) => _toggleAvailability(item['id']),
                                ),
                              ],
                            )
                          else
                            ElevatedButton(
                              onPressed: isAvail ? () => _pesanMenu(item) : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isAvail ? AppColors.primary : Colors.grey.shade400,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                isAvail ? 'Pesan' : 'Habis',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStandTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _standList.length,
      itemBuilder: (context, index) {
        final stand = _standList[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      stand['nama'] as String,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text('${stand['rating']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Lokasi: ${stand['lokasi']}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                Text('Pengelola: ${stand['pengelola']}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    stand['higienitas'] as String,
                    style: const TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPesananTab() {
    if (_pesananList.isEmpty) {
      return const Center(
        child: Text('Belum ada pesanan aktif. Silakan pilih menu di tab Menu Makanan.'),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _pesananList.length,
      itemBuilder: (context, index) {
        final p = _pesananList[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFEF3C7),
              child: Icon(Icons.takeout_dining, color: Colors.orange),
            ),
            title: Text(
              '${p['nomor']} • ${p['menu']}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Total: Rp ${p['total']} (${p['metode']})', style: const TextStyle(fontSize: 12, color: Colors.black87)),
                Text(p['waktu'] as String, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(
                  p['status'] as String,
                  style: const TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
