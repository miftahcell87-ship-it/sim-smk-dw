import 'dart:typed_data';

class UniversalPickedFile {
  final String name;
  final Uint8List bytes;
  final int size;

  UniversalPickedFile({
    required this.name,
    required this.bytes,
    required this.size,
  });
}

