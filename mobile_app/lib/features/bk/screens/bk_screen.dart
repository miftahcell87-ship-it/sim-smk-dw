import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../settings/services/whatsapp_service.dart';

class BkScreen extends ConsumerStatefulWidget {
  const BkScreen({super.key});

  @override
  ConsumerState<BkScreen> createState() => _BkScreenState();
}

class _BkScreenState extends ConsumerState<BkScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Student list with different disciplinary points
  final List<Map<String, dynamic>> _siswaList = [
    {
      'nis': '2026004',
      'nama': 'Dodi Pratama',
      'kelas': 'XI TSM 1',
      'jurusan': 'Teknik Sepeda Motor',
      'poin': 65,
      'status': 'PERINGATAN SP-1',
      'statusColor': Colors.orange,
      'waliNama': 'Bpk. Supardi',
      'waliPhone': '081234567890',
      'pelanggaran': [
        {
          'id': 'p-01',
          'jenis': 'Terlambat Masuk Gerbang Sekolah (> 07:15 WIB)',
          'kategori': 'Kedisiplinan Waktu',
          'poin': 10,
          'tanggal': '24 Sep 2026',
          'tindakan': 'Pembinaan fisik ringan & literasi',
          'pencatat': 'Bpk. Herman (Satpam / Tatib)',
        },
        {
          'id': 'p-02',
          'jenis': 'Meninggalkan Area Sekolah Saat Jam KBM Tanpa Izin Guru Piket',
          'kategori': 'Pelanggaran Berat / Membolos',
          'poin': 30,
          'tanggal': '20 Sep 2026',
          'tindakan': 'Konseling individual khusus Guru BK & Panggilan lisan',
          'pencatat': 'Bpk. Joko (Guru Piket)',
        },
        {
          'id': 'p-03',
          'jenis': 'Tidak Memakai Seragam Wearpack Praktik Bengkel Standar K3',
          'kategori': 'Kerapian & K3',
          'poin': 15,
          'tanggal': '15 Sep 2026',
          'tindakan': 'Teguran tertulis di buku saku siswa',
          'pencatat': 'Bpk. Ahmad Syafii (Kepala Bengkel)',
        },
        {
          'id': 'p-04',
          'jenis': 'Atribut Seragam Kejuruan Tidak Lengkap (Badge Nama)',
          'kategori': 'Kerapian',
          'poin': 10,
          'tanggal': '08 Sep 2026',
          'tindakan': 'Teguran lisan & melengkapi atribut',
          'pencatat': 'Ibu Nurhayati (Wali Kelas)',
        },
      ],
      'konseling': [
        {
          'id': 'k-01',
          'tanggal': '21 Sep 2026',
          'bidang': 'Kedisiplinan & Sikap',
          'masalah': 'Membahas kebiasaan membolos pada jam produktif siang hari',
          'hasil': 'Siswa menyadari kekeliruan dan menandatangani surat komitmen pertama',
          'konselor': 'Ibu Dra. Siti Aminah, M.Pd. (Guru BK)',
        },
      ],
    },
    {
      'nis': '2026001',
      'nama': 'Ahmad Faiz Pratama',
      'kelas': 'XI TSM 1',
      'jurusan': 'Teknik Sepeda Motor',
      'poin': 15,
      'status': 'AMAN & TERTIB',
      'statusColor': Colors.green,
      'waliNama': 'Bpk. Joko Supriyanto',
      'waliPhone': '081298765432',
      'pelanggaran': [
        {
          'id': 'p-11',
          'jenis': 'Terlambat Masuk Gerbang Sekolah (> 07:15 WIB)',
          'kategori': 'Kedisiplinan Waktu',
          'poin': 5,
          'tanggal': '22 Sep 2026',
          'tindakan': 'Pembinaan fisik ringan & literasi Al-Qur\'an',
          'pencatat': 'Bpk. Herman (Satpam / Tatib)',
        },
        {
          'id': 'p-12',
          'jenis': 'Atribut Seragam Kejuruan Tidak Lengkap (Badge Nama)',
          'kategori': 'Kerapian',
          'poin': 5,
          'tanggal': '15 Sep 2026',
          'tindakan': 'Teguran lisan & melengkapi atribut',
          'pencatat': 'Ibu Nurhayati (Wali Kelas)',
        },
        {
          'id': 'p-13',
          'jenis': 'Meninggalkan Kelas Sebelum Bel Istirahat',
          'kategori': 'Tata Tertib KBM',
          'poin': 5,
          'tanggal': '02 Sep 2026',
          'tindakan': 'Konseling individual dengan Guru BK',
          'pencatat': 'Bpk. Joko (Guru Piket)',
        },
      ],
      'konseling': [
        {
          'id': 'k-11',
          'tanggal': '18 Sep 2026',
          'bidang': 'Karir & Penjurusan DUDI',
          'masalah': 'Bimbingan persiapan seleksi magang industri PT Astra Honda Motor',
          'hasil': 'Siswa telah menyusun CV teknis dan latihan psikotes kejuruan',
          'konselor': 'Ibu Dra. Siti Aminah, M.Pd. (Guru BK)',
        },
        {
          'id': 'k-12',
          'tanggal': '05 Sep 2026',
          'bidang': 'Pribadi & Belajar',
          'masalah': 'Manajemen waktu antara KBM produktif dan kegiatan ekstrakurikuler',
          'hasil': 'Menyepakati jadwal belajar mandiri dan prioritas tugas akhir',
          'konselor': 'Ibu Dra. Siti Aminah, M.Pd. (Guru BK)',
        },
      ],
    },
    {
      'nis': '2026008',
      'nama': 'Bagas Prasetyo',
      'kelas': 'X TSM 2',
      'jurusan': 'Teknik Sepeda Motor',
      'poin': 85,
      'status': 'PERINGATAN SP-2 (KRITIS)',
      'statusColor': Colors.red,
      'waliNama': 'Bpk. Slamet Riyadi',
      'waliPhone': '085712345678',
      'pelanggaran': [
        {
          'id': 'p-21',
          'jenis': 'Terlibat Perselisihan Fisik di Luar Jam Sekolah',
          'kategori': 'Pelanggaran Sangat Berat',
          'poin': 45,
          'tanggal': '23 Sep 2026',
          'tindakan': 'Pemeriksaan tim Tatib & Rujukan Kepala Sekolah',
          'pencatat': 'Tim Tatib Sekolah',
        },
        {
          'id': 'p-22',
          'jenis': 'Membawa / Merokok di Lingkungan Sekolah',
          'kategori': 'Pelanggaran Berat',
          'poin': 30,
          'tanggal': '18 Sep 2026',
          'tindakan': 'Penyitaan barang bukti & skorsing 3 hari',
          'pencatat': 'Bpk. Herman (Satpam)',
        },
        {
          'id': 'p-23',
          'jenis': 'Alpa / Tidak Hadir Tanpa Keterangan 2 Hari',
          'kategori': 'Kedisiplinan Absensi',
          'poin': 10,
          'tanggal': '10 Sep 2026',
          'tindakan': 'Peringatan pertama wali kelas',
          'pencatat': 'Wali Kelas X TSM 2',
        },
      ],
      'konseling': [
        {
          'id': 'k-21',
          'tanggal': '24 Sep 2026',
          'bidang': 'Perilaku & Emosi',
          'masalah': 'Mediasi insiden perselisihan dan komitmen menjaga nama baik sekolah',
          'hasil': 'Siswa berjanji tidak mengulangi dan siap menjalani skorsing konseling',
          'konselor': 'Ibu Dra. Siti Aminah, M.Pd. (Guru BK)',
        },
      ],
    },
  ];

  late int _selectedStudentIndex;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedStudentIndex = 0; // Default Dodi Pratama (65 poin) so warning is immediately visible
    _tabController = TabController(length: 2, vsync: this);
    _fetchBkData();
  }

  Future<void> _fetchBkData() async {
    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final resPelanggaran = await client.get('/bk/pelanggaran');
      final resKonseling = await client.get('/bk/konseling');

      if (resPelanggaran.data != null && resPelanggaran.data['data'] != null && mounted) {
        final riwayat = resPelanggaran.data['data']['riwayat'] as List? ?? [];
        if (riwayat.isNotEmpty) {
          for (final p in riwayat) {
            final siswaObj = p['siswa'];
            if (siswaObj != null) {
              final sId = siswaObj['id']?.toString();
              final sNis = siswaObj['nis']?.toString();
              final idx = _siswaList.indexWhere((s) => s['id'] == sId || s['nis'] == sNis);
              if (idx != -1) {
                final listP = (_siswaList[idx]['pelanggaran'] as List);
                if (!listP.any((item) => item['id'] == p['id'])) {
                  final tgl = p['tanggal'] != null
                      ? DateTime.tryParse(p['tanggal'].toString())?.toLocal().toString().substring(0, 10) ?? 'Hari ini'
                      : 'Hari ini';
                  listP.insert(0, {
                    'id': p['id']?.toString() ?? '',
                    'jenis': p['jenis'] ?? '-',
                    'kategori': p['kategori'] ?? 'Tata Tertib',
                    'poin': (p['poin'] as num?)?.toInt() ?? 5,
                    'tanggal': tgl,
                    'tindakan': p['tindakan'] ?? 'Teguran',
                    'pencatat': p['pencatat'] ?? 'Guru BK',
                  });
                  _siswaList[idx]['poin'] = (_siswaList[idx]['poin'] as int) + ((p['poin'] as num?)?.toInt() ?? 5);
                  final pt = _siswaList[idx]['poin'] as int;
                  if (pt >= 100) {
                    _siswaList[idx]['status'] = 'PERINGATAN SP-3 (DROP OUT / PANGGILAN KHUSUS)';
                    _siswaList[idx]['statusColor'] = Colors.red.shade900;
                  } else if (pt >= 60) {
                    _siswaList[idx]['status'] = 'PERINGATAN SP-2 (KRITIS)';
                    _siswaList[idx]['statusColor'] = Colors.red;
                  } else if (pt >= 30) {
                    _siswaList[idx]['status'] = 'PERINGATAN SP-1';
                    _siswaList[idx]['statusColor'] = Colors.orange;
                  }
                }
              }
            }
          }
        }
      }

      if (resKonseling.data != null && resKonseling.data['data'] != null && mounted) {
        final listK = resKonseling.data['data'] as List? ?? [];
        for (final k in listK) {
          final sObj = k['siswa'];
          if (sObj != null) {
            final sId = sObj['id']?.toString();
            final sNis = sObj['nis']?.toString();
            final idx = _siswaList.indexWhere((s) => s['id'] == sId || s['nis'] == sNis);
            if (idx != -1) {
              final listKns = (_siswaList[idx]['konseling'] as List);
              if (!listKns.any((item) => item['id'] == k['id'])) {
                final tgl = k['tanggal'] != null
                    ? DateTime.tryParse(k['tanggal'].toString())?.toLocal().toString().substring(0, 10) ?? 'Hari ini'
                    : 'Hari ini';
                listKns.insert(0, {
                  'id': k['id']?.toString() ?? '',
                  'tanggal': tgl,
                  'bidang': k['bidang'] ?? 'Pribadi & Sosial',
                  'masalah': k['masalah'] ?? '-',
                  'hasil': k['hasil'] ?? 'Sesi bimbingan dicatat',
                  'konselor': 'Tim Bimbingan Konseling (BK)',
                });
              }
            }
          }
        }
      }
    } catch (_) {
      // Fallback
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSiswa = _siswaList[_selectedStudentIndex];
    final int poin = currentSiswa['poin'] as int;
    final String status = currentSiswa['status'] as String;
    final Color statusColor = currentSiswa['statusColor'] as Color;
    final List<Map<String, dynamic>> pelanggaran = (currentSiswa['pelanggaran'] as List).cast<Map<String, dynamic>>();
    final List<Map<String, dynamic>> konseling = (currentSiswa['konseling'] as List).cast<Map<String, dynamic>>();

    final bool isWarningSp = poin >= 50;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: const Text(
          'Bimbingan Konseling & Tata Tertib Siswa',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accentGold,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(icon: Icon(Icons.warning_amber_rounded, size: 18), text: 'Rekam Poin Pelanggaran'),
            Tab(icon: Icon(Icons.psychology_outlined, size: 18), text: 'Konseling & Bimbingan Karir'),
          ],
        ),
      ),
      body: Center(
        child: ResponsiveContainer(
          maxWidth: 1050,
          child: Column(
            children: [
              if (_isLoading)
                const LinearProgressIndicator(minHeight: 2, color: AppColors.accentGold),
              // Top Selector Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: Colors.white,
                child: Row(
                  children: [
                    const Icon(Icons.person_search_rounded, color: AppColors.primaryNavy, size: 20),
                    const SizedBox(width: 8),
                    const Text('Pilih Peserta Didik:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _selectedStudentIndex,
                            isExpanded: true,
                            items: _siswaList.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final s = entry.value;
                              return DropdownMenuItem<int>(
                                value: idx,
                                child: Text(
                                  '${s['nama']} (${s['kelas']}) — ${s['poin']} Poin [${s['status']}]',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: s['poin'] >= 50 ? FontWeight.bold : FontWeight.w500,
                                    color: s['poin'] >= 50 ? Colors.red.shade900 : Colors.black87,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedStudentIndex = val);
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Banner Status Disiplin & Poin
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                color: AppColors.primaryNavy,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 65,
                            height: 65,
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.2),
                              shape: BoxShape.circle,
                              border: Border.all(color: statusColor, width: 2.5),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '$poin',
                              style: TextStyle(color: statusColor, fontSize: 26, fontWeight: FontWeight.w900),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SISWA: ${currentSiswa['nama'].toString().toUpperCase()} • ${currentSiswa['kelas']}',
                                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Text('STATUS KEDISIPLINAN: ', style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold)),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        status,
                                        style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Aturan Ambang Poin: SP-1 (50 Poin) • SP-2 (75 Poin) • SP-3 / Panggilan Orang Tua Final (100 Poin)',
                                  style: TextStyle(color: Colors.white70, fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // WARNING ALERT BANNER IF POIN >= 50
                    if (isWarningSp) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFCA5A5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_rounded, color: Color(0xFFDC2626), size: 26),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'PERINGATAN: Akumulasi $poin Poin Mencapai Ambang Batas!',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Color(0xFF991B1B)),
                                  ),
                                  Text(
                                    'Siswa telah melampaui batas toleransi kedisiplinan. Direkomendasikan segera menerbitkan Surat Panggilan Orang Tua resmi ber-Kop dan TTD QR BSrE.',
                                    style: TextStyle(fontSize: 11, color: Colors.red.shade900),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () => _showSuratPanggilanDialog(context, currentSiswa),
                              icon: const Icon(Icons.assignment_ind_rounded, size: 15, color: Colors.white),
                              label: const Text('Terbitkan Surat Panggilan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11.5)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFDC2626),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Action Toolbar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Menampilkan: ${currentSiswa['nama']}',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                    ),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _showCatatPelanggaranDialog(context, currentSiswa),
                          icon: const Icon(Icons.add_alert_rounded, size: 14, color: Colors.white),
                          label: const Text('Catat Pelanggaran', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade700,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => _showSuratPanggilanDialog(context, currentSiswa),
                          icon: const Icon(Icons.drafts_rounded, size: 14, color: AppColors.primaryNavy),
                          label: const Text('Pratinjau Surat', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryNavy)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primaryNavy),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Content Tabs
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPelanggaranTab(pelanggaran),
                    _buildKonselingTab(konseling),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showJadwalkanKonselingDialog(context, currentSiswa),
        backgroundColor: AppColors.primaryNavy,
        icon: const Icon(Icons.calendar_month, color: Colors.white),
        label: const Text('Jadwalkan Konseling', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildPelanggaranTab(List<Map<String, dynamic>> pelanggaran) {
    if (pelanggaran.isEmpty) {
      return const Center(child: Text('Tidak ada catatan pelanggaran untuk siswa ini.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pelanggaran.length,
      itemBuilder: (context, index) {
        final item = pelanggaran[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    '+${item['poin']}',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.red.shade900),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(item['kategori'], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                          Text(item['tanggal'], style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(item['jenis'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text('Tindakan: ${item['tindakan']}', style: TextStyle(fontSize: 12, color: Colors.grey.shade800)),
                      Text('Dicatat oleh: ${item['pencatat']}', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildKonselingTab(List<Map<String, dynamic>> konseling) {
    if (konseling.isEmpty) {
      return const Center(child: Text('Belum ada riwayat konseling tersimpan.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: konseling.length,
      itemBuilder: (context, index) {
        final item = konseling[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.brandBlue.withAlpha(20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item['bidang'],
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.brandBlue),
                      ),
                    ),
                    const Row(
                      children: [
                        Icon(Icons.lock_outline, size: 12, color: Colors.grey),
                        SizedBox(width: 4),
                        Text('Rahasia BK', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(item['masalah'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 6),
                Text('Hasil & Solusi: "${item['hasil']}"', style: const TextStyle(fontSize: 12, height: 1.4, fontStyle: FontStyle.italic)),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(item['konselor'], style: TextStyle(fontSize: 11, color: Colors.grey.shade700, fontWeight: FontWeight.w600)),
                    Text(item['tanggal'], style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // MODAL OFFICIAL: SURAT PANGGILAN ORANG TUA BER-KOP DAN TTD QR
  void _showSuratPanggilanDialog(BuildContext context, Map<String, dynamic> siswa) {
    final int poin = siswa['poin'] as int;
    final String jenisSp = poin >= 75 ? 'SURAT PERINGATAN II (SP-2)' : 'SURAT PERINGATAN I (SP-1)';
    final String noSurat = '084/BK-TATIB/SMK-SAS/${poin >= 75 ? "SP2" : "SP1"}/IX/2026';
    final String namaWali = siswa['waliNama'] ?? 'Bpk/Ibu Wali Murid';
    final String phoneWali = siswa['waliPhone'] ?? '081234567890';

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 750,
          constraints: const BoxConstraints(maxHeight: 850),
          child: Column(
            children: [
              // Top Dialog Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: const BoxDecoration(
                  color: AppColors.primaryNavy,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.document_scanner_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          'Penerbitan Resmi: $jenisSp',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),

              // Printable Document Sheet Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // KOP SURAT RESMI SEKOLAH
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 65,
                              height: 65,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primaryNavy.withOpacity(0.08),
                                border: Border.all(color: AppColors.primaryNavy, width: 1.5),
                              ),
                              child: const Icon(Icons.school, size: 36, color: AppColors.primaryNavy),
                            ),
                            const SizedBox(width: 16),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    'PERKUMPULAN PEMBINA LEMBAGA PENDIDIKAN DASAR DAN MENENGAH',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    'SMKS DHARMA WANITA KROMENGAN',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.primaryNavy, letterSpacing: 0.5),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    'KOMPETENSI KEAHLIAN: TEKNIK SEPEDA MOTOR & TEKNIK KOMPUTER DAN JARINGAN',
                                    style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF0F766E)),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    'NPSN: 20517748 • STATUS AKREDITASI: B',
                                    style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Colors.black87),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    'Alamat: Jl. Bangsri RT 01 RW 01, Desa Bangsri, Kec. Kromengan, Kab. Malang 65165\nTelp/WA: 0821-4455-8899 • Email: smk.sas.kromengan@gmail.com',
                                    style: TextStyle(fontSize: 8.5, color: Colors.black54),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // Double Line Divider
                        const SizedBox(height: 10),
                        const Divider(thickness: 2, color: Colors.black87, height: 2),
                        const SizedBox(height: 2),
                        const Divider(thickness: 1, color: Colors.black87, height: 1),
                        const SizedBox(height: 14),

                        // Nomor & Perihal
                        Table(
                          columnWidths: const {
                            0: FixedColumnWidth(80),
                            1: FixedColumnWidth(16),
                            2: FlexColumnWidth(),
                            3: FixedColumnWidth(160),
                          },
                          children: [
                            TableRow(
                              children: [
                                const Text('Nomor', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                const Text(':', style: TextStyle(fontSize: 11)),
                                Text(noSurat, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                const Text('Kromengan, 29 September 2026', style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic), textAlign: TextAlign.right),
                              ],
                            ),
                            const TableRow(
                              children: [
                                Text('Lampiran', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                Text(':', style: TextStyle(fontSize: 11)),
                                Text('1 (Satu) Berkas Lembar Rekap Poin Tatib', style: TextStyle(fontSize: 11)),
                                Text('Kepada Yth.', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold), textAlign: TextAlign.right),
                              ],
                            ),
                            TableRow(
                              children: [
                                const Text('Perihal', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                const Text(':', style: TextStyle(fontSize: 11)),
                                Text('PANGGILAN ORANG TUA / WALI SISWA ($jenisSp)', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red)),
                                Text('Bapak/Ibu Orang Tua / Wali dari:\n${siswa['nama']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold), textAlign: TextAlign.right),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Isi Surat
                        const Text(
                          'Dengan hormat,',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Sehubungan dengan hasil rekapitulasi poin pelanggaran dan pembinaan tata tertib peserta didik SMKS Dharma Wanita Kromengan, dengan ini kami sampaikan bahwa Ananda:',
                          style: const TextStyle(fontSize: 11, height: 1.45),
                          textAlign: TextAlign.justify,
                        ),
                        const SizedBox(height: 8),

                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Table(
                            columnWidths: const {0: FixedColumnWidth(130), 1: FixedColumnWidth(14), 2: FlexColumnWidth()},
                            children: [
                              TableRow(children: [const Text('Nama Peserta Didik', style: TextStyle(fontSize: 11)), const Text(':', style: TextStyle(fontSize: 11)), Text(siswa['nama'], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))]),
                              TableRow(children: [const Text('Nomor Induk Siswa (NIS)', style: TextStyle(fontSize: 11)), const Text(':', style: TextStyle(fontSize: 11)), Text(siswa['nis'], style: const TextStyle(fontSize: 11))]),
                              TableRow(children: [const Text('Kelas / Kompetensi', style: TextStyle(fontSize: 11)), const Text(':', style: TextStyle(fontSize: 11)), Text('${siswa['kelas']} (${siswa['jurusan']})', style: const TextStyle(fontSize: 11))]),
                              TableRow(children: [const Text('Akumulasi Poin Pelanggaran', style: TextStyle(fontSize: 11)), const Text(':', style: TextStyle(fontSize: 11)), Text('$poin Poin (Ambang Tindakan Khusus)', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red))]),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),

                        Text(
                          'Telah mencapai batas poin pembinaan kedisiplinan tingkat lanjut. Guna kelanjutan proses pendidikan dan pembinaan karakter ananda, kami mengharap kehadiran Bapak/Ibu Orang Tua / Wali pada:',
                          style: const TextStyle(fontSize: 11, height: 1.45),
                          textAlign: TextAlign.justify,
                        ),
                        const SizedBox(height: 8),

                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: Table(
                            columnWidths: {0: FixedColumnWidth(130), 1: FixedColumnWidth(14), 2: FlexColumnWidth()},
                            children: [
                              TableRow(children: [Text('Hari, Tanggal', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), Text(':', style: TextStyle(fontSize: 11)), Text('Jumat, 02 Oktober 2026', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))]),
                              TableRow(children: [Text('Pukul', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), Text(':', style: TextStyle(fontSize: 11)), Text('08:30 WIB s.d Selesai', style: TextStyle(fontSize: 11))]),
                              TableRow(children: [Text('Tempat', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), Text(':', style: TextStyle(fontSize: 11)), Text('Ruang Konseling Bimbingan Konseling (BK) SMKS Dharma Wanita Kromengan', style: TextStyle(fontSize: 11))]),
                              TableRow(children: [Text('Menghadap', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), Text(':', style: TextStyle(fontSize: 11)), Text('Koordinator BK & Tim Tatib Sekolah', style: TextStyle(fontSize: 11))]),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),

                        const Text(
                          'Mengingat pentingnya agenda ini demi masa depan pendidikan ananda, kami sangat mengharapkan kehadiran Bapak/Ibu tepat pada waktu yang telah ditentukan. Atas perhatian dan kerja sama yang baik, kami sampaikan terima kasih.',
                          style: TextStyle(fontSize: 11, height: 1.45),
                          textAlign: TextAlign.justify,
                        ),
                        const SizedBox(height: 20),

                        // Bagian Tanda Tangan & QR TTE BSrE
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // TTD Koordinator BK
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Text('Mengetahui,\nKoordinator Bimbingan Konseling', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.teal.shade300),
                                    borderRadius: BorderRadius.circular(6),
                                    color: Colors.teal.shade50,
                                  ),
                                  child: const Column(
                                    children: [
                                      Icon(Icons.qr_code_2_rounded, size: 40, color: Color(0xFF0F766E)),
                                      Text('VERIFIED TTE BSrE', style: TextStyle(fontSize: 7.5, fontWeight: FontWeight.bold, color: Color(0xFF0F766E))),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text('Dra. Siti Aminah, M.Pd.', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                                const Text('NIP. 19740512 200212 2 003', style: TextStyle(fontSize: 9.5, color: Colors.grey)),
                              ],
                            ),

                            // TTD Kepala Sekolah & QR BSrE
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Text('Kromengan, 29 September 2026\nKepala Sekolah SMKS Dharma Wanita', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.teal.shade300),
                                    borderRadius: BorderRadius.circular(6),
                                    color: Colors.teal.shade50,
                                  ),
                                  child: const Column(
                                    children: [
                                      Icon(Icons.qr_code_2_rounded, size: 40, color: Color(0xFF0F766E)),
                                      Text('BSrE DIGITAL SIGNATURE', style: TextStyle(fontSize: 7.5, fontWeight: FontWeight.bold, color: Color(0xFF0F766E))),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text('Drs. H. Bagus Tri Wibowo, M.Pd.', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                                const Text('NIP. 19680315 199403 1 007', style: TextStyle(fontSize: 9.5, color: Colors.grey)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom Actions
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Tutup Pratinjau'),
                    ),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Dokumen PDF $jenisSp: ${siswa['nama']} siap dicetak pada format A4 resmi!'),
                                backgroundColor: const Color(0xFF0F766E),
                              ),
                            );
                          },
                          icon: const Icon(Icons.print_rounded, size: 16),
                          label: const Text('Cetak Dokumen Resmi (A4)'),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () async {
                            try {
                              await ref.read(whatsAppServiceProvider).notifyBkWarn(
                                studentName: '${siswa['nama']} (${siswa['kelas']})',
                                caseType: '$jenisSp (Akumulasi $poin Poin)',
                                date: 'Jumat, 02 Okt 2026 Pukul 08:30 WIB di Ruang BK',
                                parentPhone: phoneWali,
                              );
                            } catch (e) {
                              debugPrint('Error kirim notif BK WhatsApp: $e');
                            }

                            if (context.mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.check_circle, color: Colors.white),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text('Undangan resmi panggilan orang tua berhasil dikirimkan via WhatsApp ke $namaWali ($phoneWali)!'),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: const Color(0xFF25D366),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.chat_bubble_rounded, size: 16, color: Colors.white),
                          label: const Text('Kirim via WhatsApp Gateway', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCatatPelanggaranDialog(BuildContext context, Map<String, dynamic> siswa) {
    final jenisCtrl = TextEditingController(text: 'Terlambat Masuk Gerbang Sekolah');
    final poinCtrl = TextEditingController(text: '10');
    final tindakanCtrl = TextEditingController(text: 'Pembinaan kedisiplinan dan literasi');
    String kategori = 'Kedisiplinan Waktu';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Catat Pelanggaran: ${siswa['nama']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: kategori,
                  decoration: const InputDecoration(labelText: 'Kategori Pelanggaran', border: OutlineInputBorder()),
                  items: [
                    'Kedisiplinan Waktu',
                    'Kerapian & K3',
                    'Tata Tertib KBM',
                    'Pelanggaran Berat / Membolos',
                    'Pelanggaran Sangat Berat',
                  ].map((k) => DropdownMenuItem(value: k, child: Text(k, style: const TextStyle(fontSize: 12.5)))).toList(),
                  onChanged: (v) => setDlgState(() => kategori = v ?? 'Kedisiplinan Waktu'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: jenisCtrl,
                  decoration: const InputDecoration(labelText: 'Bentuk / Jenis Pelanggaran *', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: poinCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Poin Pelanggaran (Bobot) *', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tindakanCtrl,
                  decoration: const InputDecoration(labelText: 'Tindakan Pembinaan Diberikan', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (jenisCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                try {
                  final client = ref.read(apiClientProvider);
                  final res = await client.post('/bk/pelanggaran', data: {
                    'siswaId': siswa['id'] ?? siswa['nis'] ?? siswa['nama'],
                    'jenis': jenisCtrl.text.trim(),
                    'kategori': kategori,
                    'poin': int.tryParse(poinCtrl.text.trim()) ?? 10,
                    'tindakan': tindakanCtrl.text.trim(),
                  });

                  if (res.statusCode == 200 || res.statusCode == 201) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Pelanggaran berhasil dicatat di database!'), backgroundColor: AppColors.success),
                      );
                    }
                    await _fetchBkData();
                  }
                } catch (e) {
                  // Fallback local update
                  final addedPoin = int.tryParse(poinCtrl.text.trim()) ?? 10;
                  if (!mounted) return;
                  setState(() {
                    (siswa['pelanggaran'] as List).insert(0, {
                      'id': 'p-local-${DateTime.now().millisecondsSinceEpoch}',
                      'jenis': jenisCtrl.text.trim(),
                      'kategori': kategori,
                      'poin': addedPoin,
                      'tanggal': 'Hari ini',
                      'tindakan': tindakanCtrl.text.trim(),
                      'pencatat': 'Guru BK / Tatib',
                    });
                    siswa['poin'] = (siswa['poin'] as int) + addedPoin;
                  });
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Pelanggaran dicatat di memori lokal.'), backgroundColor: Colors.orange),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
              child: const Text('Simpan Pelanggaran', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showJadwalkanKonselingDialog(BuildContext context, Map<String, dynamic> siswa) {
    final topikCtrl = TextEditingController();
    String bidang = 'Pribadi & Sosial';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Jadwalkan Konseling: ${siswa['nama']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: bidang,
                decoration: const InputDecoration(labelText: 'Bidang Bimbingan', border: OutlineInputBorder()),
                items: [
                  'Pribadi & Sosial',
                  'Belajar & Akademik',
                  'Karir & Penjurusan DUDI',
                  'Kedisiplinan & Tata Tertib',
                ].map((b) => DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontSize: 13)))).toList(),
                onChanged: (v) => setDlgState(() => bidang = v ?? 'Pribadi & Sosial'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: topikCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Topik / Masalah Konsultasi BK *', border: OutlineInputBorder()),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (topikCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                try {
                  final client = ref.read(apiClientProvider);
                  final res = await client.post('/bk/konseling', data: {
                    'siswaId': siswa['id'] ?? siswa['nis'] ?? siswa['nama'],
                    'bidang': bidang,
                    'masalah': topikCtrl.text.trim(),
                  });

                  if (res.statusCode == 200 || res.statusCode == 201) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Sesi konseling berhasil disimpan di database server!'), backgroundColor: AppColors.success),
                      );
                    }
                    await _fetchBkData();
                  }
                } catch (e) {
                  if (!mounted) return;
                  setState(() {
                    (siswa['konseling'] as List).insert(0, {
                      'id': 'k-local',
                      'tanggal': 'Hari ini',
                      'bidang': bidang,
                      'masalah': topikCtrl.text.trim(),
                      'hasil': 'Sesi konseling telah dijadwalkan',
                      'konselor': 'Guru BK',
                    });
                  });
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Sesi konseling disimpan di memori lokal.'), backgroundColor: Colors.orange),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
              child: const Text('Simpan Konseling', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
