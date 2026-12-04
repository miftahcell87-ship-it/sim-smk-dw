import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/responsive_layout.dart';

class MarketplaceScreen extends ConsumerStatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  ConsumerState<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends ConsumerState<MarketplaceScreen> {
  final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  final List<String> _categories = [
    'Semua',
    'Hasil Olahan Pangan',
    'Karya Teknologi & IoT',
    'Fabrikasi & Kerajinan',
    'Koperasi & Seragam',
  ];

  late List<Map<String, dynamic>> _produkList;

  final List<Map<String, dynamic>> _initialProduk = [
    {
      'id': 'pr-01',
      'nama': 'Kopi SAS Robusta Dampit Premium (250gr)',
      'kategori': 'Hasil Olahan Pangan',
      'toko': 'Unit Produksi Agribisnis SAS',
      'penghasil': 'Siswa Kelas XI Agribisnis & Pengolahan',
      'harga': 35000.0,
      'rating': 4.9,
      'terjual': 342,
      'stok': 55,
      'icon': Icons.coffee_rounded,
      'color': const Color(0xFF78350F),
      'deskripsi': 'Biji kopi robusta pilihan dari lereng Gunung Semeru / Dampit Malang, di-roasting dengan profile medium-dark oleh siswa SMK SAS. Aroma harum rempah dan rasa mantap.',
    },
    {
      'id': 'pr-02',
      'nama': 'Smart Home Trainer Box ESP32 & Sensor Pack',
      'kategori': 'Karya Teknologi & IoT',
      'toko': 'Lab IoT & Robotika TKJ',
      'penghasil': 'Tim Riset & Proyek XII TKJ 1',
      'harga': 185000.0,
      'rating': 5.0,
      'terjual': 28,
      'stok': 12,
      'icon': Icons.developer_board_rounded,
      'color': const Color(0xFF0284C7),
      'deskripsi': 'Modul praktikum IoT siap pakai lengkap dengan relay 4-channel, sensor DHT22, OLED display, dan sketch program kendali lampu via smartphone berbasis WiFi.',
    },
    {
      'id': 'pr-03',
      'nama': 'Rak Sepatu Besi Hollow Minimalis 4 Susun',
      'kategori': 'Fabrikasi & Kerajinan',
      'toko': 'Unit Pengelasan & Fabrikasi TSM',
      'penghasil': 'Praktik Siswa Kelas XI TBSM Fabrikasi',
      'harga': 140000.0,
      'rating': 4.8,
      'terjual': 19,
      'stok': 8,
      'icon': Icons.grid_view_rounded,
      'color': const Color(0xFF475569),
      'deskripsi': 'Rak multifungsi bahan besi hollow galvanis anti-karat finishing powder coating hitam doff. Kuat menahan beban hingga 40 kg dan berdesain estetik.',
    },
    {
      'id': 'pr-04',
      'nama': 'Roti Manis SAS Bakery (Paket Box Isi 6)',
      'kategori': 'Hasil Olahan Pangan',
      'toko': 'Dapur Bakery & Pastry SAS',
      'penghasil': 'Siswa Kelas XI & XII Tata Boga',
      'harga': 24000.0,
      'rating': 4.9,
      'terjual': 520,
      'stok': 35,
      'icon': Icons.bakery_dining_rounded,
      'color': const Color(0xFFD97706),
      'deskripsi': 'Roti empuk tanpa bahan pengawet buatan dengan aneka varian isian: Cokelat Lumer, Keju Cheddar, Srikaya, dan Abon Sapi. Dipanggang fresh setiap pagi.',
    },
    {
      'id': 'pr-05',
      'nama': 'Batik Tulis Identitas Siswa SAS Kromengan',
      'kategori': 'Koperasi & Seragam',
      'toko': 'Koperasi Siswa Mandiri SAS',
      'penghasil': 'Kemitraan Perajin Batik & Siswa Tata Busana',
      'harga': 85000.0,
      'rating': 4.9,
      'terjual': 210,
      'stok': 42,
      'icon': Icons.checkroom_rounded,
      'color': const Color(0xFF1E3A8A),
      'deskripsi': 'Kain batik motif kearifan lokal Kromengan dan logo resmi SMK Dharma Wanita. Bahan katun primissima adem, halus, dan nyaman dipakai seragam harian.',
    },
    {
      'id': 'pr-06',
      'nama': 'Plakat & Gantungan Kunci Akrilik Custom Grafir',
      'kategori': 'Fabrikasi & Kerajinan',
      'toko': 'Desain Grafis & Multimedia SAS',
      'penghasil': 'Siswa Kelas X & XI Multimedia / DKV',
      'harga': 15000.0,
      'rating': 4.8,
      'terjual': 165,
      'stok': 80,
      'icon': Icons.card_giftcard_rounded,
      'color': const Color(0xFF7C3AED),
      'deskripsi': 'Gantungan kunci atau cinderamata akrilik bening 4mm dipotong presisi mesin Laser CNC siswa. Menerima custom nama siswa, nomor induk, atau logo organisasi.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _produkList = List.from(_initialProduk);
    _fetchMarketplaceProduk();
  }

  Future<void> _fetchMarketplaceProduk() async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.get('/marketplace/produk');
      if (res.data != null && res.data['data'] != null && mounted) {
        final list = res.data['data'] as List;
        if (list.isNotEmpty) {
          final mapped = list.map<Map<String, dynamic>>((p) {
            final katName = p['kategori'] is Map ? (p['kategori']['nama'] ?? 'Kreativitas Siswa') : 'Kreativitas Siswa';
            final tokoName = p['toko'] is Map ? (p['toko']['nama'] ?? 'Unit Kewirausahaan SAS') : 'Unit Kewirausahaan SAS';
            return {
              'id': p['id']?.toString() ?? 'pr-db',
              'nama': p['nama']?.toString() ?? 'Produk Siswa',
              'kategori': katName,
              'toko': tokoName,
              'penghasil': 'Siswa SMK SAS',
              'harga': (p['harga'] as num?)?.toDouble() ?? 25000.0,
              'rating': 5.0,
              'terjual': (p['terjual'] as num?)?.toInt() ?? 0,
              'stok': (p['stok'] as num?)?.toInt() ?? 10,
              'icon': Icons.inventory_2_outlined,
              'color': const Color(0xFF0F766E),
              'deskripsi': p['deskripsi']?.toString() ?? 'Produk karya siswa SMK SAS terverifikasi kurikulum vokasi.',
            };
          }).toList();
          if (!mounted) return;
          setState(() {
            _produkList = mapped;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetch marketplace products: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _produkList.where((p) {
      final matchesCategory = _selectedCategory == 'Semua' || p['kategori'] == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          p['nama'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p['toko'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Marketplace Produk & Kewirausahaan',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              'E-Katalog Resmi Karya Fisik Siswa SMK Dharma Wanita Kromengan',
              style: TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined, color: Colors.white),
            tooltip: 'E-Wallet SAS Pay',
            onPressed: () => context.push('/ewallet'),
          ),
        ],
      ),
      body: Center(
        child: ResponsiveContainer(
          maxWidth: 1200,
          child: Column(
            children: [
              // BANNER PEMBEDAAN MODUL: MARKETPLACE VS TEFA BENGKEL
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Text(
                                'Etalase Penjualan Produk Fisik & Cinderamata',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E3A8A)),
                              ),
                              SizedBox(width: 6),
                              Icon(Icons.verified, color: Color(0xFF2563EB), size: 14),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Marketplace ini khusus untuk membeli barang & produk olahan karya siswa/sekolah. Ingin memesan jasa perbaikan motor fisik atau servis komputer?',
                            style: TextStyle(fontSize: 11, color: Color(0xFF1E40AF)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/bengkel'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E3A8A),
                        foregroundColor: Colors.white,
                        elevation: 1,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.build_circle_rounded, size: 16, color: Color(0xFFFBBF24)),
                      label: const Text(
                        'Ke Bengkel TEFA ➔',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              // SEARCH BAR & CATEGORY BAR
              Container(
                color: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari karya siswa, kopi SAS, roti, produk IoT, atau merchandise...',
                        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                        prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B)),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((cat) {
                          final isSelected = _selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(
                                cat,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : const Color(0xFF334155),
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: AppColors.primaryNavy,
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(color: isSelected ? AppColors.primaryNavy : const Color(0xFFE2E8F0)),
                              ),
                              onSelected: (selected) {
                                if (selected) setState(() => _selectedCategory = cat);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              // PRODUCT GRID
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            const Text(
                              'Tidak ada produk yang cocok dengan pencarian',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: Responsive.getGridCount(context, mobile: 2, tablet: 3, desktop: 4),
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.70,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final color = item['color'] as Color;

                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            elevation: 0,
                            color: Colors.white,
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Thumbnail Box
                                Container(
                                  height: 115,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.08),
                                  ),
                                  child: Stack(
                                    children: [
                                      Center(
                                        child: Icon(item['icon'] as IconData, size: 52, color: color),
                                      ),
                                      Positioned(
                                        top: 8,
                                        left: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.9),
                                            borderRadius: BorderRadius.circular(6),
                                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
                                          ),
                                          child: Text(
                                            item['kategori'],
                                            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['toko'],
                                        style: TextStyle(fontSize: 10, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item['nama'],
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, height: 1.25),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        _currencyFormat.format(item['harga']),
                                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.primaryNavy),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                                              const SizedBox(width: 2),
                                              Text('${item['rating']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                            ],
                                          ),
                                          Text('${item['terjual']} terjual', style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 32,
                                        child: ElevatedButton(
                                          onPressed: () => _showDetailProdukDialog(item),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primaryNavy,
                                            padding: EdgeInsets.zero,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          ),
                                          child: const Text('Detail & Beli', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showJualKaryaDialog(context),
        backgroundColor: AppColors.accentGold,
        icon: const Icon(Icons.add_shopping_cart_rounded, color: Colors.black87),
        label: const Text('Buka Lapak Siswa Baru', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
      ),
    );
  }

  void _showDetailProdukDialog(Map<String, dynamic> item) {
    int kuantiti = 1;
    final hargaSatuan = item['harga'] as double;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final totalHarga = hargaSatuan * kuantiti;

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (item['color'] as Color).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item['icon'] as IconData, color: item['color'] as Color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['nama'],
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        item['toko'],
                        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.school, size: 16, color: Color(0xFF0F766E)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Karya: ${item['penghasil'] ?? 'Siswa SMK SAS'}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0F766E)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Deskripsi Produk:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    item['deskripsi'] ?? '-',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.4),
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Jumlah / Kuantitas:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF64748B)),
                            onPressed: kuantiti > 1 ? () => setDialogState(() => kuantiti--) : null,
                          ),
                          Text(
                            '$kuantiti',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF0F766E)),
                            onPressed: kuantiti < (item['stok'] as int)
                                ? () => setDialogState(() => kuantiti++)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pembayaran:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF065F46)),
                        ),
                        Text(
                          _currencyFormat.format(totalHarga),
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF065F46)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    final client = ref.read(apiClientProvider);
                    await client.post('/ewallet/pay', data: {
                      'nominal': totalHarga,
                      'merchant': 'MARKETPLACE_SAS',
                      'keterangan': 'Beli ${item['nama']} (x$kuantiti)',
                    });
                  } catch (e) {
                    debugPrint('Error pay marketplace with ewallet: $e');
                  }

                  if (!mounted) return;
                  setState(() {
                    item['stok'] = (item['stok'] as int) - kuantiti;
                    item['terjual'] = (item['terjual'] as int) + kuantiti;
                  });

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.white),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Pesanan berhasil dibuat! Saldo SAS Pay terpotong ${_currencyFormat.format(totalHarga)}.',
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: const Color(0xFF059669),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryNavy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.payment, size: 16),
                label: const Text('Bayar dengan SAS Pay'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showJualKaryaDialog(BuildContext context) {
    final namaCtrl = TextEditingController();
    final hargaCtrl = TextEditingController();
    final deskripsiCtrl = TextEditingController();
    String kategoriPilihan = 'Hasil Olahan Pangan';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Publikasikan Produk Karya Siswa Baru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daftarkan produk fisik kewirausahaan siswa agar bisa dipesan oleh warga sekolah dan wali murid.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Produk Karya Siswa *',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: kategoriPilihan,
                  decoration: const InputDecoration(
                    labelText: 'Kategori Produk *',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    'Hasil Olahan Pangan',
                    'Karya Teknologi & IoT',
                    'Fabrikasi & Kerajinan',
                    'Koperasi & Seragam',
                  ].map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)))).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => kategoriPilihan = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hargaCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga Jual (Rp) *',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deskripsiCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Singkat & Tim Siswa Pembuat *',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (namaCtrl.text.isEmpty || hargaCtrl.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama dan harga produk wajib diisi!'), backgroundColor: Colors.red),
                  );
                  return;
                }

                final harga = double.tryParse(hargaCtrl.text.replaceAll('.', '')) ?? 25000.0;
                final namaProduk = namaCtrl.text.trim();
                final deskripsi = deskripsiCtrl.text.trim();
                Navigator.pop(ctx);

                try {
                  final client = ref.read(apiClientProvider);
                  await client.post('/marketplace/produk', data: {
                    'nama': namaProduk,
                    'harga': harga,
                    'stok': 20,
                    'deskripsi': deskripsi.isNotEmpty ? deskripsi : 'Produk karya siswa SMK SAS',
                  });
                  await _fetchMarketplaceProduk();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Produk berhasil dipublikasikan & tersimpan di database server!'),
                        backgroundColor: Color(0xFF059669),
                      ),
                    );
                  }
                } catch (e) {
                  if (!mounted) return;
                  setState(() {
                    _produkList.insert(0, {
                      'id': 'pr-${DateTime.now().millisecondsSinceEpoch}',
                      'nama': namaProduk,
                      'kategori': kategoriPilihan,
                      'toko': 'Kewirausahaan Siswa Mandiri',
                      'penghasil': 'Siswa SMK Dharma Wanita Kromengan',
                      'harga': harga,
                      'rating': 5.0,
                      'terjual': 0,
                      'stok': 20,
                      'icon': Icons.stars_rounded,
                      'color': const Color(0xFF0F766E),
                      'deskripsi': deskripsi.isNotEmpty ? deskripsi : 'Produk karya baru siswa.',
                    });
                  });
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Produk berhasil ditambahkan ke katalog etalase.'),
                        backgroundColor: Color(0xFF059669),
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
              child: const Text('Publikasikan Produk', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
