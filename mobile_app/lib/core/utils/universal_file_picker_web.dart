import 'dart:async';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';
import 'universal_file_picker_models.dart';

Future<UniversalPickedFile?> pickFilePlatform({
  required List<String> allowedExtensions,
  required String label,
}) async {
  final completer = Completer<UniversalPickedFile?>();

  final acceptAttr = allowedExtensions
      .map((e) => e.startsWith('.') ? e.toLowerCase() : '.${e.toLowerCase()}')
      .join(',');

  final input = html.FileUploadInputElement()
    ..accept = acceptAttr
    ..multiple = false
    ..style.display = 'none';

  html.document.body?.children.add(input);

  StreamSubscription? changeSub;
  StreamSubscription? cancelSub;
  StreamSubscription? focusSub;

  void cleanup() {
    changeSub?.cancel();
    cancelSub?.cancel();
    focusSub?.cancel();
    try {
      input.remove();
    } catch (_) {}
  }

  changeSub = input.onChange.listen((_) {
    final files = input.files;
    if (files == null || files.isEmpty) {
      cleanup();
      if (!completer.isCompleted) completer.complete(null);
      return;
    }

    final file = files.first;
    final reader = html.FileReader();
    reader.onLoadEnd.listen((_) {
      cleanup();
      final result = reader.result;
      if (result is Uint8List) {
        if (!completer.isCompleted) {
          completer.complete(UniversalPickedFile(
            name: file.name,
            bytes: result,
            size: result.length,
          ));
        }
      } else if (result is ByteBuffer) {
        final bytes = result.asUint8List();
        if (!completer.isCompleted) {
          completer.complete(UniversalPickedFile(
            name: file.name,
            bytes: bytes,
            size: bytes.length,
          ));
        }
      } else {
        if (!completer.isCompleted) completer.complete(null);
      }
    });
    reader.onError.listen((_) {
      cleanup();
      if (!completer.isCompleted) completer.complete(null);
    });
    reader.readAsArrayBuffer(file);
  });

  cancelSub = input.on['cancel'].listen((_) {
    cleanup();
    if (!completer.isCompleted) completer.complete(null);
  });

  // Fallback jika browser tidak memicu event 'cancel' saat dialog ditutup
  focusSub = html.window.onFocus.listen((_) {
    Timer(const Duration(milliseconds: 500), () {
      if (!completer.isCompleted && (input.files == null || input.files!.isEmpty)) {
        cleanup();
        completer.complete(null);
      }
    });
  });

  input.click();
  return completer.future;
}

