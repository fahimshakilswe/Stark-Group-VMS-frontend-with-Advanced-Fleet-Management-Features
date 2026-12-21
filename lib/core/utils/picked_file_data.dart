import 'dart:typed_data';

/// Represents a file picked by the user for upload.
class PickedFileData {
  final String name;
  final Uint8List bytes;
  final String mimeType;
  final int size;

  const PickedFileData({
    required this.name,
    required this.bytes,
    required this.mimeType,
    required this.size,
  });
}
