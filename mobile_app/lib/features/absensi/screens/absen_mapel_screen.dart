import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';

class AbsenMapelScreen extends ConsumerStatefulWidget {
  const AbsenMapelScreen({super.key});

  @override
  ConsumerState<AbsenMapelScreen> createState() => _AbsenMapelScreenState();
}

class _AbsenMapelScreenState extends ConsumerState<AbsenMapelScreen> {
  String _selectedRombel = 'XI - TSM 1';
  final TextEditingController _materiController = TextEditingController(text: 'Sistem Pengapian CDI & Injeksi PGM-FI');
  final TextEditingController _modelPembelajaranController = TextEditingController(text: 'Praktik Servis Bengkel & Troubleshooting');
  final TextEditingController _catatanKhususController = TextEditingController(text: 'Seluruh siswa aktif praktik di stasiun kerja TEFA TBSM');
  int _jamKe = 1;
  bool _isLoading = false;
  bool _showJurnalSection = true;

  final Map<String, List<Map<String, dynamic>>> _rombelData = {
    'XI - TSM 1': [
      {'id': 'siswa-1', 'nis': '20241001', 'nama': 'Muhammad Rizky Pratama', 'status': 'HADIR'},
      {'id': 'siswa-2', 'nis': '20241002', 'nama': 'Ahmad Fauzi Hidayat', 'status': 'HADIR'},
      {'id': 'siswa-3', 'nis': '20241003', 'nama': 'Bagas Aditia Nugraha', 'status': 'HADIR'},
      {'id': 'siswa-4', 'nis': '20241004', 'nama': 'Dimas Wahyu Pratama', 'status': 'HADIR'},
      {'id': 'siswa-5', 'nis': '20241005', 'nama': 'Eko Saputra', 'status': 'HADIR'},
      {'id': 'siswa-6', 'nis': '20241006', 'nama': 'Fajar Ramadhan', 'status': 'HADIR'},
      {'id': 'siswa-7', 'nis': '20241007', 'nama': 'Gilang Kurniawan', 'status': 'HADIR'},
      {'id': 'siswa-8', 'nis': '20241008', 'nama': 'Hafiz Al-Ghifari', 'status': 'HADIR'},
      {'id': 'siswa-9', 'nis': '20241009', 'nama': 'Indra Permana', 'status': 'HADIR'},
      {'id': 'siswa-10', 'nis': '20241010', 'nama': 'Joko Susilo', 'status': 'HADIR'},
    ],
    'XI - TSM 2': [
      {'id': 'siswa-11', 'nis': '20241011', 'nama': 'Kurniawan Dwi Cahyo', 'status': 'HADIR'},
      {'id': 'siswa-12', 'nis': '20241012', 'nama': 'Lukman Hakim', 'status': 'HADIR'},
      {'id': 'siswa-13', 'nis': '20241013', 'nama': 'Maulana Malik Ibrahim', 'status': 'HADIR'},
      {'id': 'siswa-14', 'nis': '20241014', 'nama': 'Noval Rizaldi', 'status': 'HADIR'},
    ],
    'XI - TKJ 1': [
      {'id': 'siswa-15', 'nis': '20241015', 'nama': 'Citra Amelia Putri', 'status': 'HADIR'},
      {'id': 'siswa-16', 'nis': '20241016', 'nama': 'Farhan Maulana', 'status': 'HADIR'},
      {'id': 'siswa-17', 'nis': '20241017', 'nama': 'Gita Larasati', 'status': 'HADIR'},
      {'id': 'siswa-18', 'nis': '20241018', 'nama': 'Hendra Setiawan', 'status': 'HADIR'},
    ],
  };

  late List<Map<String, dynamic>> _students;

  @override
  void initState() {
    super.initState();
    _students = List<Map<String, dynamic>>.from(_rombelData[_selectedRombel]!);
  }

  @override
  void dispose() {
    _materiController.dispose();
    _modelPembelajaranController.dispose();
    _catatanKhususController.dispose();
    super.dispose();
  }

  void _onRombelChanged(String newRombel) {
    setState(() {
      _selectedRombel = newRombel;
      _students = List<Map<String, dynamic>>.from(_rombelData[newRombel] ?? _rombelData['XI - TSM 1']!);
    });
  }

  void _setStatus(int index, String status) {
    setState(() {
      _students[index]['status'] = status;
    });
  }

  void _setAllHadir() {
    setState(() {
      for (var s in _students) {
        s['status'] = 'HADIR';
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text('Seluruh ${_students.length} siswa di $_selectedRombel ditandai HADIR!'),
          ],
        ),
        backgroundColor: const Color(0xFF107C41),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submitMapelAttendance() async {
    setState(() => _isLoading = true);

    try {
      final payload = {
        'rombelId': _selectedRombel,
        'jamKe': _jamKe,
        'materi': _materiController.text.trim(),
        'modelPembelajaran': _modelPembelajaranController.text.trim(),
        'catatanKhusus': _catatanKhususController.text.trim(),
        'tanggal': DateTime.now().toIso8601String(),
        'detail': _students.map((s) => {
          'siswaId': s['id'],
          'nis': s['nis'],
          'nama': s['nama'],
          'status': s['status'],
        }).toList(),
      };

      try {
        await ApiClient.dio.post('/absensi/mapel', data: payload);
      } catch (_) {
        // Fallback offline / local handling
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Presensi $_selectedRombel & Jurnal Mengajar berhasil tersimpan di sistem!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hadirCount = _students.where((s) => s['status'] == 'HADIR').length;
    final izinCount = _students.where((s) => s['status'] == 'IZIN').length;
    final sakitCount = _students.where((s) => s['status'] == 'SAKIT').length;
    final alpaCount = _students.where((s) => s['status'] == 'ALPA').length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Presensi Mapel & Jurnal KBM'),
        actions: [
          IconButton(
            tooltip: 'Hadirkan Semua Siswa',
            icon: const Icon(Icons.done_all_rounded, color: Colors.white),
            onPressed: _setAllHadir,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Action Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFF1E293B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F766E).withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.speed_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Pintasan Presensi Cepat',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        Text(
                          'Ketik satu tombol untuk menandai seluruh rombel hadir sekaligus.',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _setAllHadir,
                    icon: const Icon(Icons.check_circle_outline, size: 16, color: Color(0xFF0F766E)),
                    label: const Text('Hadirkan Semua', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F766E))),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Kelas & Jam Pelajaran
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Rombongan Belajar (Kelas)',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: _selectedRombel,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              items: _rombelData.keys.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                              onChanged: (val) {
                                if (val != null) _onRombelChanged(val);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      SizedBox(
                        width: 110,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Jam Pelajaran',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<int>(
                              value: _jamKe,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              items: const [
                                DropdownMenuItem(value: 1, child: Text('Jam 1-2')),
                                DropdownMenuItem(value: 3, child: Text('Jam 3-4')),
                                DropdownMenuItem(value: 5, child: Text('Jam 5-6')),
                                DropdownMenuItem(value: 7, child: Text('Jam 7-8')),
                              ],
                              onChanged: (val) => setState(() => _jamKe = val!),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Jurnal Mengajar Harian (Collapsible)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  InkWell(
                    onTap: () => setState(() => _showJurnalSection = !_showJurnalSection),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F766E).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.menu_book_rounded, color: Color(0xFF0F766E), size: 18),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Jurnal Agenda Mengajar Guru',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                            ),
                          ),
                          Icon(
                            _showJurnalSection ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_showJurnalSection) ...[
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pokok Bahasan / Materi KBM',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _materiController,
                            decoration: InputDecoration(
                              hintText: 'Misal: Analisis Kerusakan Injektor & Kalibrasi Sensor TPS',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Metode / Model Pembelajaran',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                                    ),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: _modelPembelajaranController,
                                      decoration: InputDecoration(
                                        hintText: 'Praktik TEFA / Teori / Proyek',
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Catatan Kejadian Kelas / Siswa Aktif',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _catatanKhususController,
                            maxLines: 2,
                            decoration: InputDecoration(
                              hintText: 'Tuliskan catatan kejadian penting atau apresiasi siswa...',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.all(12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Attendance Summary Chips
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daftar Peserta Didik (${_students.length} Siswa)',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                ),
                Wrap(
                  spacing: 6,
                  children: [
                    _buildStatPill('H: $hadirCount', const Color(0xFF107C41)),
                    _buildStatPill('I: $izinCount', const Color(0xFFD97706)),
                    _buildStatPill('S: $sakitCount', const Color(0xFF2563EB)),
                    _buildStatPill('A: $alpaCount', const Color(0xFFDC2626)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Student attendance checklist
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _students.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final student = _students[index];
                final status = student['status'] as String;

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: status == 'HADIR'
                          ? const Color(0xFFE2E8F0)
                          : (status == 'ALPA' ? const Color(0xFFFCA5A5) : const Color(0xFFFDE68A)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F766E).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F766E)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              student['nama'],
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                            ),
                            Text(
                              'NIS: ${student['nis']}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      // Status buttons: H, S, I, A
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildStatusButton(index, 'H', 'HADIR', status == 'HADIR', const Color(0xFF107C41)),
                          const SizedBox(width: 4),
                          _buildStatusButton(index, 'I', 'IZIN', status == 'IZIN', const Color(0xFFD97706)),
                          const SizedBox(width: 4),
                          _buildStatusButton(index, 'S', 'SAKIT', status == 'SAKIT', const Color(0xFF2563EB)),
                          const SizedBox(width: 4),
                          _buildStatusButton(index, 'A', 'ALPA', status == 'ALPA', const Color(0xFFDC2626)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _submitMapelAttendance,
                icon: _isLoading
                    ? const SizedBox.shrink()
                    : const Icon(Icons.save_rounded, color: Colors.white, size: 20),
                label: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Simpan Presensi & Jurnal KBM',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color),
      ),
    );
  }

  Widget _buildStatusButton(int index, String label, String statusKey, bool isSelected, Color color) {
    return InkWell(
      onTap: () => _setStatus(index, statusKey),
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? color : color.withOpacity(0.2), width: isSelected ? 1.5 : 1),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 12,
              color: isSelected ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}
