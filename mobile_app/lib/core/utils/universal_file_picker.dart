import 'universal_file_picker_models.dart';
import 'universal_file_picker_stub.dart'
    if (dart.library.html) 'universal_file_picker_web.dart';

export 'universal_file_picker_models.dart';

/// Pick a spreadsheet file (.xlsx, .xls, .csv).
/// Uses native HTML FileUploadInputElement on Web (zero MissingPluginException),
/// and file_selector on Mobile/Desktop.
Future<UniversalPickedFile?> pickUniversalSpreadsheetFile({
  List<String> allowedExtensions = const ['xlsx', 'xls', 'csv'],
}) async {
  return pickFilePlatform(allowedExtensions: allowedExtensions, label: 'Berkas Spreadsheet');
}

/// Pick a general file (.xlsx, .xls, .csv, .pdf, .doc, .docx, .jpg, .jpeg, .png).
Future<UniversalPickedFile?> pickUniversalFile({
  List<String> allowedExtensions = const ['xlsx', 'xls', 'csv', 'pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
}) async {
  return pickFilePlatform(allowedExtensions: allowedExtensions, label: 'Berkas Dokumen');
}
