import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/executive_dashboard_model.dart';
import '../providers/executive_dashboard_provider.dart';

class WakaProgramDetailDialog extends ConsumerStatefulWidget {
  final String bidangTitle;
  final String bidangKey; // KURIKULUM, KESISWAAN, SARPRAS, HUMAS
  final Color themeColor;
  final IconData icon;

  const WakaProgramDetailDialog({
    super.key,
    required this.bidangTitle,
    required this.bidangKey,
    required this.themeColor,
    required this.icon,
  });

  static Future<void> show(
    BuildContext context, {
    required String bidangTitle,
    required String bidangKey,
    required Color themeColor,
    required IconData icon,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: WakaProgramDetailDialog(
          bidangTitle: bidangTitle,
          bidangKey: bidangKey,
          themeColor: themeColor,
          icon: icon,
        ),
      ),
    );
  }

  @override
  ConsumerState<WakaProgramDetailDialog> createState() => _WakaProgramDetailDialogState();
}

class _WakaProgramDetailDialogState extends ConsumerState<WakaProgramDetailDialog> {
  String _selectedStatus = 'SEMUA';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  List<ProgramKerjaDetailItem> _programs = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPrograms();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPrograms() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await ref.read(executiveDashboardProvider.notifier).fetchProgramKerjaList(
            bidang: widget.bidangKey,
            status: _selectedStatus == 'SEMUA' ? null : _selectedStatus,
            search: _searchQuery.isEmpty ? null : _searchQuery,
          );
      if (!mounted) return;
      setState(() {
        _programs = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat rincian program kerja: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isDesktop = screenSize.width > 900;

    final totalCount = _programs.length;
    final selesaiCount = _programs.filterStatus('SELESAI');
    final prosesCount = _programs.filterStatus('PROSES');
    final belumCount = _programs.filterStatus('BELUM') + _programs.filterStatus('RENCANA');
    final percent = totalCount > 0 ? ((selesaiCount / totalCount) * 100).round() : 0;

    return Container(
      width: isDesktop ? 960 : double.infinity,
      height: screenSize.height * 0.88,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 25, offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          // 1. DIALOG HEADER (WARNA KHUSUS SESUAI WAKA)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: widget.themeColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.icon, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.bidangTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Manajemen Target, Pelaksanaan & Evaluasi Program Kerja',
                        style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 11),
                      ),
                    ],
                  ),
                ),
                // Tombol + Tambah Program Baru
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push('/tugas-tambahan');
                  },
                  icon: const Icon(Icons.verified_outlined, size: 16),
                  label: const Text('Jobdesk & KPI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(color: Colors.white, width: 1.2),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => _openAddProgramDialog(),
                  icon: const Icon(Icons.add_task, size: 16),
                  label: const Text('Tambah Program', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: widget.themeColor,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.white),
                  tooltip: 'Tutup',
                ),
              ],
            ),
          ),

          // 2. SUMMARY KPI & FILTER BAR
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                // Quick KPI Mini Bar
                Row(
                  children: [
                    _buildMiniKpiBadge('Total Program', '$totalCount', Icons.assignment, const Color(0xFF0284C7)),
                    const SizedBox(width: 8),
                    _buildMiniKpiBadge('Selesai', '$selesaiCount', Icons.check_circle, const Color(0xFF16A34A)),
                    const SizedBox(width: 8),
                    _buildMiniKpiBadge('Dalam Proses', '$prosesCount', Icons.hourglass_top, const Color(0xFFD97706)),
                    const SizedBox(width: 8),
                    _buildMiniKpiBadge('Belum', '$belumCount', Icons.cancel, const Color(0xFFDC2626)),
                    const SizedBox(width: 8),
                    _buildMiniKpiBadge('Ketercapaian', '$percent%', Icons.pie_chart, widget.themeColor),
                  ],
                ),
                const SizedBox(height: 14),

                // Search Bar & Filter Chips
                Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          _searchQuery = val;
                          _loadPrograms();
                        },
                        style: const TextStyle(fontSize: 12),
                        decoration: InputDecoration(
                          hintText: 'Cari nama program, target, atau PIC...',
                          hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                          prefixIcon: const Icon(Icons.search, size: 18),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 16),
                                  onPressed: () {
                                    _searchController.clear();
                                    _searchQuery = '';
                                    _loadPrograms();
                                  },
                                )
                              : null,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 6,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip('SEMUA', 'Semua'),
                            const SizedBox(width: 6),
                            _buildFilterChip('SELESAI', 'Terlaksana', color: const Color(0xFF16A34A)),
                            const SizedBox(width: 6),
                            _buildFilterChip('PROSES', 'Dalam Proses', color: const Color(0xFFD97706)),
                            const SizedBox(width: 6),
                            _buildFilterChip('BELUM', 'Belum Terlaksana', color: const Color(0xFFDC2626)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // 3. DAFTAR KARTU PROGRAM KERJA (BODY LIST)
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Memuat rincian target & program kerja...', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  )
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red, size: 40),
                            const SizedBox(height: 8),
                            Text(_errorMessage!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                            const SizedBox(height: 12),
                            ElevatedButton(onPressed: _loadPrograms, child: const Text('Coba Lagi')),
                          ],
                        ),
                      )
                    : _programs.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.assignment_turned_in_outlined, color: Colors.grey.shade400, size: 48),
                                const SizedBox(height: 10),
                                const Text(
                                  'Tidak ada program kerja yang sesuai filter',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF64748B)),
                                ),
                                const SizedBox(height: 4),
                                const Text('Klik "Tambah Program" di atas untuk menambahkan agenda baru', style: TextStyle(color: Colors.grey, fontSize: 11)),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _programs.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final item = _programs[index];
                              return _buildProgramCard(context, item);
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniKpiBadge(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 9, color: Color(0xFF64748B)), overflow: TextOverflow.ellipsis),
                  Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String key, String label, {Color? color}) {
    final isSelected = _selectedStatus == key;
    final activeColor = color ?? widget.themeColor;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedStatus = key;
        });
        _loadPrograms();
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildProgramCard(BuildContext context, ProgramKerjaDetailItem item) {
    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    switch (item.status.toUpperCase()) {
      case 'SELESAI':
        statusColor = const Color(0xFF16A34A);
        statusLabel = 'TERLAKSANA (SELESAI)';
        statusIcon = Icons.check_circle;
        break;
      case 'PROSES':
        statusColor = const Color(0xFFD97706);
        statusLabel = 'DALAM PROSES';
        statusIcon = Icons.hourglass_top;
        break;
      default:
        statusColor = const Color(0xFFDC2626);
        statusLabel = 'BELUM TERLAKSANA';
        statusIcon = Icons.cancel;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x05000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Title & Status Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.program,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                      ),
                      if (item.kegiatan.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(item.kegiatan, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, color: statusColor, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 20, color: Color(0xFFF1F5F9)),

            // Middle Grid: Target, Sasaran, PIC, Deadline
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                if (item.target.isNotEmpty)
                  _buildMetaItem(Icons.track_changes, 'Target', item.target, const Color(0xFF0284C7)),
                if (item.sasaran.isNotEmpty)
                  _buildMetaItem(Icons.groups_outlined, 'Sasaran', item.sasaran, const Color(0xFF475569)),
                _buildMetaItem(Icons.person_pin, 'Penanggung Jawab (PIC)', item.pic, const Color(0xFF7C3AED)),
                if (item.deadline != null)
                  _buildMetaItem(Icons.calendar_today, 'Batas Waktu', item.deadline!, const Color(0xFFE11D48)),
                if (item.anggaran > 0)
                  _buildMetaItem(Icons.monetization_on_outlined, 'Anggaran', 'Rp ${item.anggaran.toStringAsFixed(0)}', const Color(0xFF16A34A)),
              ],
            ),

            if (item.hasil.isNotEmpty || item.kendala.isNotEmpty || item.evaluasi.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.hasil.isNotEmpty)
                      _buildNoteRow('Hasil Kinerja', item.hasil, const Color(0xFF16A34A)),
                    if (item.kendala.isNotEmpty)
                      _buildNoteRow('Kendala Lapangan', item.kendala, const Color(0xFFDC2626)),
                    if (item.evaluasi.isNotEmpty)
                      _buildNoteRow('Evaluasi & Catatan Kepsek', item.evaluasi, const Color(0xFF0284C7)),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),
            // Bottom Action Strip: Quick One-Click Status Changers
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Tombol Ubah Status Langsung
                Row(
                  children: [
                    const Text('Ubah Status:', style: TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
                    const SizedBox(width: 6),
                    _buildStatusActionBtn(item, 'SELESAI', '✓ Selesai', const Color(0xFF16A34A)),
                    const SizedBox(width: 4),
                    _buildStatusActionBtn(item, 'PROSES', '⏳ Proses', const Color(0xFFD97706)),
                    const SizedBox(width: 4),
                    _buildStatusActionBtn(item, 'BELUM', '✖ Belum', const Color(0xFFDC2626)),
                  ],
                ),
                // Tombol Edit Evaluasi & Hapus
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => _openEditDialog(item),
                      icon: const Icon(Icons.rate_review_outlined, size: 14),
                      label: const Text('Input Evaluasi', style: TextStyle(fontSize: 11)),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF0284C7),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 16, color: Colors.grey),
                      tooltip: 'Hapus Program',
                      onPressed: () => _confirmDelete(item.id),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaItem(IconData icon, String label, String value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text('$label: ', style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
        Text(value, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
      ],
    );
  }

  Widget _buildNoteRow(String title, String desc, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 10, color: Color(0xFF334155)),
          children: [
            TextSpan(text: '• $title: ', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            TextSpan(text: desc),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusActionBtn(ProgramKerjaDetailItem item, String statusTarget, String label, Color color) {
    final isCurrent = item.status.toUpperCase() == statusTarget;

    return InkWell(
      onTap: isCurrent
          ? null
          : () async {
              final ok = await ref.read(executiveDashboardProvider.notifier).updateProgramStatus(
                    id: item.id,
                    status: statusTarget,
                  );
              if (!mounted) return;
              if (ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Status program "${item.program}" diperbarui ke $statusTarget'),
                    backgroundColor: color,
                    duration: const Duration(seconds: 2),
                  ),
                );
                _loadPrograms();
              }
            },
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isCurrent ? color : color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: isCurrent ? Colors.white : color,
          ),
        ),
      ),
    );
  }

  // DIALOG EDIT EVALUASI / CATATAN
  void _openEditDialog(ProgramKerjaDetailItem item) {
    final hasilCtrl = TextEditingController(text: item.hasil);
    final kendalaCtrl = TextEditingController(text: item.kendala);
    final evaluasiCtrl = TextEditingController(text: item.evaluasi);
    final tindakLanjutCtrl = TextEditingController(text: item.tindakLanjut);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Input Evaluasi: ${item.program}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: hasilCtrl,
                  decoration: const InputDecoration(labelText: 'Hasil Kinerja / Ketercapaian', hintText: 'Contoh: 100% Guru selesai supervisi modul'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: kendalaCtrl,
                  decoration: const InputDecoration(labelText: 'Kendala yang Dihadapi', hintText: 'Contoh: 2 guru izin sakit'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: evaluasiCtrl,
                  decoration: const InputDecoration(labelText: 'Catatan Evaluasi Kepala Sekolah', hintText: 'Contoh: Dijadwalkan supervisi susulan'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tindakLanjutCtrl,
                  decoration: const InputDecoration(labelText: 'Rencana Tindak Lanjut (RTL)', hintText: 'Contoh: Koordinasi dengan Waka Kurikulum'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await ref.read(executiveDashboardProvider.notifier).updateProgramStatus(
                    id: item.id,
                    status: item.status,
                    hasil: hasilCtrl.text,
                    kendala: kendalaCtrl.text,
                    evaluasi: evaluasiCtrl.text,
                    tindakLanjut: tindakLanjutCtrl.text,
                  );
              if (!mounted) return;
              if (ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Evaluasi & catatan berhasil disimpan'), backgroundColor: Colors.green),
                );
                _loadPrograms();
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // DIALOG TAMBAH PROGRAM BARU
  void _openAddProgramDialog() {
    final progCtrl = TextEditingController();
    final kegCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final sasaranCtrl = TextEditingController();
    final picCtrl = TextEditingController(text: widget.bidangTitle);
    String status = 'RENCANA';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Tambah Program: ${widget.bidangTitle}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: progCtrl,
                    decoration: const InputDecoration(labelText: 'Nama Program Kerja *', hintText: 'Contoh: Uji Kompetensi Keahlian (UKK)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: kegCtrl,
                    decoration: const InputDecoration(labelText: 'Rincian Kegiatan', hintText: 'Contoh: Penyelenggaraan uji sertifikasi asesor BNSP'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: targetCtrl,
                    decoration: const InputDecoration(labelText: 'Target Kuantitatif', hintText: 'Contoh: 100% Siswa Kompeten'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: sasaranCtrl,
                    decoration: const InputDecoration(labelText: 'Sasaran', hintText: 'Contoh: Siswa Kelas XII Semua Jurusan'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: picCtrl,
                    decoration: const InputDecoration(labelText: 'Penanggung Jawab (PIC)', hintText: 'Contoh: Ketua Kompetensi Keahlian'),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Text('Status Awal: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      DropdownButton<String>(
                        value: status,
                        items: const [
                          DropdownMenuItem(value: 'RENCANA', child: Text('Belum Terlaksana')),
                          DropdownMenuItem(value: 'PROSES', child: Text('Dalam Proses')),
                          DropdownMenuItem(value: 'SELESAI', child: Text('Selesai')),
                        ],
                        onChanged: (v) {
                          if (v != null) setDialogState(() => status = v);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (progCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                final ok = await ref.read(executiveDashboardProvider.notifier).createProgramKerja({
                  'bidang': widget.bidangKey,
                  'program': progCtrl.text.trim(),
                  'kegiatan': kegCtrl.text.trim(),
                  'target': targetCtrl.text.trim(),
                  'sasaran': sasaranCtrl.text.trim(),
                  'pic': picCtrl.text.trim(),
                  'status': status,
                });
                if (!mounted) return;
                if (ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Program kerja baru berhasil ditambahkan!'), backgroundColor: Colors.green),
                  );
                  _loadPrograms();
                }
              },
              child: const Text('Tambah Program'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Program Kerja', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        content: const Text('Apakah Anda yakin ingin menghapus program kerja ini dari database?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await ref.read(executiveDashboardProvider.notifier).deleteProgramKerja(id);
              if (!mounted) return;
              if (ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Program kerja berhasil dihapus'), backgroundColor: Colors.red),
                );
                _loadPrograms();
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

extension ProgramListExt on List<ProgramKerjaDetailItem> {
  int filterStatus(String s) {
    return where((item) => item.status.toUpperCase() == s).length;
  }
}

