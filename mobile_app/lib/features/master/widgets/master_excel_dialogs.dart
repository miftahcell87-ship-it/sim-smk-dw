import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/image_provider_helper.dart';
import '../../../core/utils/universal_downloader.dart';
import '../../../core/utils/universal_file_picker.dart';

class MasterExcelDialogs {
  static void showImportDialog(
    BuildContext context, {
    required String kategori,
    required Future<void> Function() onImportSuccess,
    required void Function(String cleanType, List<dynamic> importedData) onApplyImportedRows,
  }) {
    final parentContext = context;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        bool overwriteExisting = true;
        bool autoGenerateAccount = true;
        bool syncPhotosToCard = true;
        bool fileSelected = false;
        Uint8List? selectedFileBytes;
        String fileName = '';
        String fileSize = '';
        bool isProcessingFile = false;
        bool isSubmittingImport = false;
        String? uploadErrorMessage;

        List<Map<String, dynamic>> siswaPreview = [];
        List<Map<String, dynamic>> genericPreviewData = [];

        final cleanType = kategori.toLowerCase().contains('guru') || kategori.toLowerCase().contains('gtk')
            ? 'guru'
            : (kategori.toLowerCase().contains('rombel')
                ? 'rombel'
                : (kategori.toLowerCase().contains('mapel')
                    ? 'mapel'
                    : (kategori.toLowerCase().contains('jadwal') ? 'jadwal' : 'siswa')));

        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickExcelFile() async {
              try {
                setDialogState(() {
                  isProcessingFile = true;
                  uploadErrorMessage = null;
                });

                final UniversalPickedFile? picked = await pickUniversalSpreadsheetFile(
                  allowedExtensions: ['xlsx', 'xls', 'csv'],
                );

                if (picked == null) {
                  setDialogState(() => isProcessingFile = false);
                  return;
                }

                final file = picked;
                fileName = file.name;
                selectedFileBytes = file.bytes;
                fileSelected = true;

                final bytes = file.bytes;
                if (bytes.isEmpty) {
                  setDialogState(() {
                    isProcessingFile = false;
                    uploadErrorMessage = 'Berkas kosong atau tidak dapat diakses.';
                  });
                  return;
                }

                final double sizeKb = bytes.lengthInBytes / 1024;
                final String sizeStr = sizeKb > 1024
                    ? '${(sizeKb / 1024).toStringAsFixed(2)} MB'
                    : '${sizeKb.toStringAsFixed(1)} KB';

                // Panggil API backend untuk parse preview nyata
                try {
                  final base64File = 'data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64,${base64Encode(bytes)}';
                  final res = await ApiClient.dio.post('/excel/import', data: {
                    'base64': base64File,
                    'filename': file.name,
                    'type': cleanType,
                    'previewOnly': true,
                  });

                  if (res.data != null && res.data['success'] == true && res.data['data'] != null) {
                    final previewRows = (res.data['data']['previewRows'] as List? ?? []);
                    setDialogState(() {
                      fileSelected = true;
                      selectedFileBytes = bytes;
                      fileName = file.name;
                      fileSize = sizeStr;
                      if (cleanType == 'siswa') {
                        siswaPreview = List<Map<String, dynamic>>.from(previewRows);
                      } else {
                        genericPreviewData = List<Map<String, dynamic>>.from(previewRows);
                      }
                      isProcessingFile = false;
                    });
                  } else {
                    throw Exception(res.data?['message'] ?? 'Format file tidak sesuai template');
                  }
                } catch (parseErr) {
                  debugPrint('[PREVIEW-PARSE-ERR] $parseErr');
                  // Tampilkan pesan eror asli agar admin tahu bila format file tidak sesuai template
                  setDialogState(() {
                    fileSelected = false;
                    selectedFileBytes = null;
                    fileName = '';
                    fileSize = '';
                    isProcessingFile = false;
                    uploadErrorMessage = 'Gagal membaca struktur berkas Excel/CSV. Pastikan menggunakan template resmi (${parseErr.toString().replaceFirst('Exception: ', '')}).';
                  });
                }
              } catch (err) {
                setDialogState(() {
                  isProcessingFile = false;
                  uploadErrorMessage = 'Gagal membuka berkas: $err';
                });
              }
            }

            Future<void> submitImport() async {
              if (selectedFileBytes == null && !fileSelected) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Silakan pilih berkas Excel/CSV terlebih dahulu!')),
                );
                return;
              }

              setDialogState(() {
                isSubmittingImport = true;
                uploadErrorMessage = null;
              });

              try {
                final base64File = selectedFileBytes != null
                    ? 'data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64,${base64Encode(selectedFileBytes!)}'
                    : '';

                final res = await ApiClient.dio.post('/excel/import', data: {
                  'base64': base64File,
                  'filename': fileName,
                  'type': cleanType,
                  'overwrite': overwriteExisting,
                  'autoGenerateAccount': autoGenerateAccount,
                  'syncPhotos': syncPhotosToCard,
                  'previewOnly': false,
                  'customRows': cleanType == 'siswa' ? siswaPreview : genericPreviewData,
                });

                if (res.data != null && res.data['success'] == true) {
                  final inserted = res.data['data']?['insertedCount'] ?? 0;
                  final updated = res.data['data']?['updatedCount'] ?? 0;
                  final importedData = (res.data['data']?['data'] as List?) ?? [];

                  onApplyImportedRows(cleanType, importedData);

                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                  await onImportSuccess();
                  if (parentContext.mounted) {
                    ScaffoldMessenger.of(parentContext).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, color: Colors.white),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Sukses! Berhasil mengimpor data $kategori: $inserted data baru ditambahkan, $updated data diperbarui ke database.',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: const Color(0xFF107C41),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  }
                } else {
                  throw Exception(res.data?['message'] ?? 'Gagal memproses data impor Excel');
                }
              } catch (err) {
                setDialogState(() {
                  isSubmittingImport = false;
                  uploadErrorMessage = 'Gagal mengimpor data: $err';
                });
              }
            }

            final int totalPreviewRows = cleanType == 'siswa' ? siswaPreview.length : genericPreviewData.length;

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF107C41).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.table_chart, color: Color(0xFF107C41), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Import Data $kategori via Excel', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text(
                          cleanType == 'siswa'
                              ? 'Dukungan 14 Kolom: NIS, NISN, Nama, Pas Foto, TTL, Rombel, Jurusan, Akun & WA'
                              : 'Dukungan file .xlsx, .xls, dan format .csv',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 950,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Banner Unduh Template
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: Colors.blue, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cleanType == 'siswa' ? 'Format Standar 14 Kolom Terverifikasi' : 'Gunakan Format Standar',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue),
                                  ),
                                  Text(
                                    cleanType == 'siswa'
                                        ? 'Template mencakup Pas Foto (URL/link), Tempat/Tgl Lahir, Rombel dari Master, Jurusan, Email & Password Login Siswa.'
                                        : 'Pastikan header kolom sesuai template resmi SMK SAS agar sinkronisasi tidak error.',
                                    style: TextStyle(fontSize: 11, color: Colors.blue.shade900),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    final cleanName = cleanType == 'guru'
                                        ? 'Guru_GTK'
                                        : (cleanType == 'mapel'
                                            ? 'Mata_Pelajaran'
                                            : (cleanType == 'rombel'
                                                ? 'Rombel'
                                                : (cleanType == 'jadwal' ? 'Jadwal_Pelajaran' : 'Siswa')));
                                    final fileName = 'Template_Import_${cleanName}_2026.xlsx';
                                    final staticUrl = '/templates/$fileName';
                                    await triggerUniversalDownload(staticUrl, fileName: fileName);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Row(
                                            children: [
                                              const Icon(Icons.download_done, color: Colors.white),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text('Mengunduh $fileName...'),
                                              ),
                                            ],
                                          ),
                                          action: SnackBarAction(
                                            label: 'Buka File',
                                            textColor: Colors.yellow,
                                            onPressed: () => triggerUniversalDownload(staticUrl, fileName: fileName),
                                          ),
                                          backgroundColor: const Color(0xFF107C41),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.download, size: 14, color: Colors.white),
                                  label: const Text('Unduh Template (.xlsx)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1E40AF),
                                    visualDensity: VisualDensity.compact,
                                    elevation: 1,
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final cleanName = cleanType == 'guru'
                                        ? 'Guru_GTK'
                                        : (cleanType == 'mapel'
                                            ? 'Mata_Pelajaran'
                                            : (cleanType == 'rombel'
                                                ? 'Rombel'
                                                : (cleanType == 'jadwal' ? 'Jadwal_Pelajaran' : 'Siswa')));
                                    final fileName = 'Template_Import_${cleanName}_2026.csv';
                                    final staticUrl = '/templates/$fileName';
                                    await triggerUniversalDownload(staticUrl, fileName: fileName);
                                  },
                                  icon: const Icon(Icons.table_rows, size: 14, color: Colors.blue),
                                  label: const Text('Unduh CSV', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue)),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.blue),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // UPLOAD DROPZONE / FILE PICKER AREA
                      InkWell(
                        onTap: isProcessingFile || isSubmittingImport ? null : pickExcelFile,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                          decoration: BoxDecoration(
                            color: fileSelected ? const Color(0xFF107C41).withOpacity(0.06) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: fileSelected ? const Color(0xFF107C41) : const Color(0xFFCBD5E1),
                              width: fileSelected ? 2 : 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                fileSelected ? Icons.check_circle_rounded : Icons.cloud_upload_rounded,
                                size: 44,
                                color: fileSelected ? const Color(0xFF107C41) : const Color(0xFF0F766E),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                fileSelected ? fileName : 'Pilih Berkas Excel (.xlsx, .xls) atau .csv dari Komputer',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: fileSelected ? const Color(0xFF107C41) : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                fileSelected
                                    ? 'Ukuran: $fileSize • Status: Siap Diimpor ($totalPreviewRows Baris Terbaca)'
                                    : 'Maksimal 10 MB • Mendukung format .xlsx, .xls, dan .csv',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 12),
                              if (isProcessingFile) ...[
                                const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
                                const SizedBox(height: 6),
                                const Text('Membaca & memvalidasi data Excel...', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              ] else ...[
                                ElevatedButton.icon(
                                  onPressed: pickExcelFile,
                                  icon: Icon(fileSelected ? Icons.sync_rounded : Icons.folder_open_rounded, size: 16),
                                  label: Text(
                                    fileSelected ? 'Ganti File Excel Lain' : 'TELUSURI / PILIH FILE DARI KOMPUTER',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: fileSelected ? Colors.grey.shade700 : const Color(0xFF107C41),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    elevation: 2,
                                  ),
                                ),
                              ],
                              if (uploadErrorMessage != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: Colors.red.shade200),
                                  ),
                                  child: Text(
                                    uploadErrorMessage!,
                                    style: TextStyle(color: Colors.red.shade700, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // PRATINJAU DATA SECTION
                      Row(
                        children: [
                          Text('Pratinjau Data Terdeteksi ($totalPreviewRows Baris)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          const Spacer(),
                          if (fileSelected && totalPreviewRows > 0) ...[
                            OutlinedButton.icon(
                              onPressed: () {
                                setDialogState(() {
                                  siswaPreview.clear();
                                  genericPreviewData.clear();
                                  fileSelected = false;
                                  selectedFileBytes = null;
                                  fileName = '';
                                });
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Daftar pratinjau impor telah dikosongkan.')),
                                  );
                                }
                              },
                              icon: const Icon(Icons.delete_sweep, size: 14, color: Colors.red),
                              label: Text('Kosongkan Semua ($totalPreviewRows)', style: const TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.red),
                                backgroundColor: Colors.red.shade50,
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (cleanType == 'siswa' && fileSelected)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF107C41).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text('14 Kolom Standar + Pas Foto', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF107C41))),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      if (!fileSelected)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.table_chart_outlined, size: 36, color: Colors.grey.shade400),
                              const SizedBox(height: 8),
                              Text(
                                'Belum Ada Berkas yang Dipilih',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey.shade700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Silakan klik tombol "TELUSURI / PILIH FILE DARI KOMPUTER" di atas untuk memilih berkas Excel.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                              ),
                            ],
                          ),
                        )
                      else if (cleanType == 'siswa' && siswaPreview.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.person_off_outlined, size: 36, color: Colors.red.shade400),
                              const SizedBox(height: 8),
                              Text('Semua Siswa Telah Dihapus dari Daftar Impor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.red.shade800)),
                              const SizedBox(height: 4),
                              Text('Daftar pratinjau kosong. Silakan klik "Ganti File Excel Lain" di atas jika ingin memilih berkas Excel lain.', style: TextStyle(fontSize: 11, color: Colors.grey.shade700), textAlign: TextAlign.center),
                            ],
                          ),
                        )
                      else
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: cleanType == 'siswa'
                                ? Scrollbar(
                                    thumbVisibility: true,
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(minWidth: 800),
                                        child: DataTable(
                                          headingRowHeight: 40,
                                          dataRowHeight: 52,
                                          columnSpacing: 16,
                                          headingRowColor: MaterialStateProperty.all(Colors.grey.shade100),
                                          columns: const [
                                            DataColumn(label: Text('Aksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.red))),
                                            DataColumn(label: Text('No', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                            DataColumn(label: Text('Nama Lengkap Siswa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                            DataColumn(label: Text('NIS / NISN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                            DataColumn(label: Text('Rombel & Jurusan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                            DataColumn(label: Text('TTL & Kontak', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                            DataColumn(label: Text('Status Impor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                          ],
                                          rows: siswaPreview.map((s) {
                                            final String namaStr = (s['nama'] ?? s['namaLengkap'] ?? 'Siswa').toString();
                                            final String nisStr = (s['nis'] ?? '-').toString();
                                            final String nisnStr = (s['nisn'] ?? '-').toString();
                                            final String rombelStr = (s['rombel'] is Map ? s['rombel']['nama'] : (s['rombel'] ?? '-')).toString();
                                            final String jurusanStr = (s['jurusan'] ?? '-').toString();
                                            final String jkStr = (s['jk'] ?? s['jenisKelamin'] ?? 'L').toString();
                                            final String ttlStr = (s['ttl'] ?? s['tempatLahir'] ?? '-').toString();
                                            final String emailStr = (s['email'] ?? '-').toString();
                                            final String waStr = (s['waOrtu'] ?? '-').toString();
                                            final ImageProvider? fotoProvider = resolveImageProvider(s['foto']?.toString());

                                            return DataRow(
                                              cells: [
                                                DataCell(
                                                  ElevatedButton.icon(
                                                    onPressed: () {
                                                      setDialogState(() {
                                                        siswaPreview.removeWhere((item) =>
                                                            identical(item, s) ||
                                                            (s['nis'] != null && s['nis'].toString().isNotEmpty && item['nis'] == s['nis']) ||
                                                            (s['nama'] != null && item['nama'] == s['nama']));
                                                      });
                                                      if (context.mounted) {
                                                        ScaffoldMessenger.of(context).showSnackBar(
                                                          SnackBar(
                                                            content: Text('Siswa "$namaStr" dihapus dari daftar impor.'),
                                                            backgroundColor: Colors.red.shade800,
                                                            duration: const Duration(seconds: 2),
                                                          ),
                                                        );
                                                      }
                                                    },
                                                    icon: const Icon(Icons.delete_forever, size: 12, color: Colors.white),
                                                    label: const Text('Hapus', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor: Colors.red.shade700,
                                                      visualDensity: VisualDensity.compact,
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                                      elevation: 0,
                                                    ),
                                                  ),
                                                ),
                                                DataCell(
                                                  Text('#${siswaPreview.indexOf(s) + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.grey)),
                                                ),
                                                DataCell(
                                                  Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      CircleAvatar(
                                                        radius: 13,
                                                        backgroundImage: fotoProvider,
                                                        backgroundColor: Colors.blue.shade50,
                                                        child: fotoProvider == null
                                                            ? Text(
                                                                namaStr.isNotEmpty ? namaStr.substring(0, 1).toUpperCase() : 'S',
                                                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
                                                              )
                                                            : null,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Column(
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(namaStr, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                                          Text('JK: $jkStr', style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                DataCell(
                                                  Text('NIS: $nisStr\nNISN: $nisnStr', style: const TextStyle(fontSize: 10, fontFamily: 'monospace')),
                                                ),
                                                DataCell(
                                                  Column(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(rombelStr, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue)),
                                                      Text(jurusanStr, style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)),
                                                    ],
                                                  ),
                                                ),
                                                DataCell(
                                                  Column(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(ttlStr, style: const TextStyle(fontSize: 10)),
                                                      Text('WA: $waStr • $emailStr', style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)),
                                                    ],
                                                  ),
                                                ),
                                                DataCell(
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFF107C41).withOpacity(0.12),
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: const Text('Valid: Siap Diimpor', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF107C41))),
                                                  ),
                                                ),
                                              ],
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    ),
                                  )
                                : Column(
                                    children: [
                                      Container(
                                        color: Colors.grey.shade100,
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        child: Row(
                                          children: [
                                            Expanded(flex: 3, child: Text(cleanType == 'rombel' ? 'Rombel' : (cleanType == 'jadwal' ? 'Hari & Jam' : 'NIP/Kode'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                            Expanded(flex: 4, child: Text(cleanType == 'rombel' ? 'Tingkat & Jurusan' : (cleanType == 'jadwal' ? 'Rombel & Mapel' : 'Nama GTK / Mapel'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                            Expanded(flex: 3, child: Text(cleanType == 'rombel' ? 'Wali Kelas' : (cleanType == 'jadwal' ? 'Guru & Ruangan' : 'Jabatan / Beban'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                            const SizedBox(width: 50, child: Text('Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                            const SizedBox(width: 70, child: Text('Aksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.red))),
                                          ],
                                        ),
                                      ),
                                      ...genericPreviewData.map((row) => Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          border: Border(top: BorderSide(color: Colors.grey.shade200)),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(flex: 3, child: Text(row['col1'] ?? row['nip'] ?? row['kode'] ?? '-', style: const TextStyle(fontSize: 11, fontFamily: 'monospace'))),
                                            Expanded(flex: 4, child: Text(row['col2'] ?? row['nama'] ?? '-', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
                                            Expanded(flex: 3, child: Text(row['col3'] ?? row['jabatan'] ?? row['kelompok'] ?? '-', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary))),
                                            SizedBox(
                                              width: 50,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF107C41).withOpacity(0.12),
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text(row['status'] ?? 'Valid', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF107C41)), textAlign: TextAlign.center),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            SizedBox(
                                              width: 66,
                                              child: ElevatedButton.icon(
                                                onPressed: () {
                                                  setDialogState(() {
                                                    genericPreviewData.remove(row);
                                                  });
                                                },
                                                icon: const Icon(Icons.delete_forever, size: 11, color: Colors.white),
                                                label: const Text('Hapus', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.red.shade700,
                                                  visualDensity: VisualDensity.compact,
                                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                                  elevation: 0,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )),
                                    ],
                                  ),
                          ),
                        ),
                      const SizedBox(height: 12),

                      CheckboxListTile(
                        value: overwriteExisting,
                        onChanged: (val) => setDialogState(() => overwriteExisting = val ?? true),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text('Timpa data jika NISN/NIP sudah ada di database', style: TextStyle(fontSize: 12)),
                      ),
                      CheckboxListTile(
                        value: autoGenerateAccount,
                        onChanged: (val) => setDialogState(() => autoGenerateAccount = val ?? true),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text('Otomatis generate akun login siswa (Email & Default Password)', style: TextStyle(fontSize: 12)),
                      ),
                      if (cleanType == 'siswa')
                        CheckboxListTile(
                          value: syncPhotosToCard,
                          onChanged: (val) => setDialogState(() => syncPhotosToCard = val ?? true),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text('Sinkronisasi Pas Foto 3x4 ke Kartu Pelajar Digital SAS ID', style: TextStyle(fontSize: 12)),
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmittingImport ? null : () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton.icon(
                  onPressed: (!fileSelected || isSubmittingImport || isProcessingFile) ? null : submitImport,
                  icon: isSubmittingImport
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.file_upload, color: Colors.white, size: 16),
                  label: Text(
                    isSubmittingImport
                        ? 'Mengimpor Data...'
                        : 'Mulai Impor ($totalPreviewRows Data)',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF107C41),
                    disabledBackgroundColor: Colors.grey.shade400,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static void showExportDialog(BuildContext context, {required String kategori, required int totalCount}) {
    showDialog(
      context: context,
      builder: (ctx) {
        String format = 'xlsx';
        bool includeHeader = true;
        bool onlyActive = false;
        bool includeCredentials = true;
        bool includePhotoLinks = true;
        bool includeParentContact = true;

        // totalCount diteruskan melalui parameter

        final List<String> siswaColumns = [
          'NIS', 'NISN', 'Nama Lengkap', 'Pas Foto 3x4 (URL)', 'Tempat Lahir', 'Tanggal Lahir',
          'Jenis Kelamin', 'Agama', 'Rombel / Kelas', 'Jurusan', 'Email Login Akun', 'Password Default',
          'No. WA Orang Tua', 'Status Keaktifan'
        ];

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF107C41).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.file_download, color: Color(0xFF107C41), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Export Data $kategori ke Excel', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text(
                          kategori == 'Siswa'
                              ? 'Unduh master data 14 atribut siswa lengkap beserta kredensial akun'
                              : 'Unduh data rekapitulasi sekolah dalam format spreadsheet',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 580,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF107C41).withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF107C41).withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.description, color: Color(0xFF107C41), size: 24),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Data_${kategori.replaceAll(' ', '_')}_SMK_SAS_${DateTime.now().year}.xlsx',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF107C41)),
                                  ),
                                  Text(
                                    kategori == 'Siswa'
                                        ? 'Total $totalCount siswa siap diekspor ke 14 kolom terstruktur Dapodik'
                                        : 'Total $totalCount baris data siap diekspor lengkap dengan header kolom',
                                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (kategori == 'Siswa') ...[
                        const Text('Daftar 14 Kolom Yang Akan Diekspor:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: siswaColumns.map((col) {
                            final isHighlight = col.contains('Foto') || col.contains('Email') || col.contains('Password');
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isHighlight ? const Color(0xFF107C41).withOpacity(0.1) : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: isHighlight ? const Color(0xFF107C41).withOpacity(0.4) : Colors.grey.shade300,
                                ),
                              ),
                              child: Text(
                                col,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
                                  color: isHighlight ? const Color(0xFF107C41) : AppColors.textPrimary,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                      ],
                      const Text('Format Dokumen:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => setDialogState(() => format = 'xlsx'),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: format == 'xlsx' ? const Color(0xFF107C41).withOpacity(0.1) : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: format == 'xlsx' ? const Color(0xFF107C41) : Colors.transparent, width: 1.5),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.table_view, color: format == 'xlsx' ? const Color(0xFF107C41) : Colors.grey, size: 20),
                                    const SizedBox(width: 8),
                                    const Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Excel (.xlsx)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                        Text('Ms. Excel 2016-365', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InkWell(
                              onTap: () => setDialogState(() => format = 'csv'),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: format == 'csv' ? const Color(0xFF107C41).withOpacity(0.1) : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: format == 'csv' ? const Color(0xFF107C41) : Colors.transparent, width: 1.5),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.format_align_justify, color: format == 'csv' ? const Color(0xFF107C41) : Colors.grey, size: 20),
                                    const SizedBox(width: 8),
                                    const Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('CSV (.csv)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                        Text('Comma-separated text', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      CheckboxListTile(
                        value: includeHeader,
                        onChanged: (val) => setDialogState(() => includeHeader = val ?? true),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text('Sertakan Baris Judul Kolom (Header Field)', style: TextStyle(fontSize: 12)),
                      ),
                      CheckboxListTile(
                        value: onlyActive,
                        onChanged: (val) => setDialogState(() => onlyActive = val ?? false),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text('Hanya ekspor data yang berstatus AKTIF', style: TextStyle(fontSize: 12)),
                      ),
                      if (kategori == 'Siswa') ...[
                        CheckboxListTile(
                          value: includeCredentials,
                          onChanged: (val) => setDialogState(() => includeCredentials = val ?? true),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text('Sertakan Kredensial Akun (Email & Password Login)', style: TextStyle(fontSize: 12)),
                        ),
                        CheckboxListTile(
                          value: includePhotoLinks,
                          onChanged: (val) => setDialogState(() => includePhotoLinks = val ?? true),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text('Sertakan Tautan Link Pas Foto 3x4 Siswa', style: TextStyle(fontSize: 12)),
                        ),
                        CheckboxListTile(
                          value: includeParentContact,
                          onChanged: (val) => setDialogState(() => includeParentContact = val ?? true),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text('Sertakan Nomor Kontak WhatsApp Orang Tua / Wali', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ],
                  ),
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
                    final cleanType = kategori.toLowerCase().contains('guru')
                        ? 'guru'
                        : (kategori.toLowerCase().contains('rombel')
                            ? 'rombel'
                            : (kategori.toLowerCase().contains('mapel')
                                ? 'mapel'
                                : (kategori.toLowerCase().contains('jadwal') ? 'jadwal' : 'siswa')));
                    final downloadUrl = await getSecureDownloadUrl('${ApiEndpoints.baseUrl}/excel/export?type=$cleanType&format=$format&active=$onlyActive');
                    await triggerUniversalDownload(downloadUrl);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(Icons.download_done, color: Colors.white),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Mengunduh Data_${kategori.replaceAll(' ', '_')}_SMK_DW_${DateTime.now().year}.$format...',
                                ),
                              ),
                            ],
                          ),
                          backgroundColor: const Color(0xFF107C41),
                          duration: const Duration(seconds: 4),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.download, color: Colors.white, size: 16),
                  label: Text('Unduh Spreadsheet (.$format)', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF107C41),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
