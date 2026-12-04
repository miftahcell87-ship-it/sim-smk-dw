import 'package:flutter/foundation.dart';
import 'package:file_selector/file_selector.dart';
import 'universal_file_picker_models.dart';

Future<UniversalPickedFile?> pickFilePlatform({
  required List<String> allowedExtensions,
  required String label,
}) async {
  try {
    final typeGroup = XTypeGroup(
      label: label,
      extensions: allowedExtensions.isNotEmpty ? allowedExtensions : null,
    );

    final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    return UniversalPickedFile(
      name: file.name,
      bytes: bytes,
      size: bytes.length,
    );
  } catch (e) {
    debugPrint('[UNIVERSAL-PICKER] file_selector error: $e');
    final XFile? file = await openFile();
    if (file == null) return null;

    final ext = file.name.split('.').last.toLowerCase();
    if (allowedExtensions.isEmpty || allowedExtensions.contains(ext)) {
      final bytes = await file.readAsBytes();
      return UniversalPickedFile(
        name: file.name,
        bytes: bytes,
        size: bytes.length,
      );
    }
    return null;
  }
}

