import 'dart:typed_data';

/// Non-web fallback (the application targets Flutter Web).
void downloadOrOpenBytes({
  required Uint8List bytes,
  required String filename,
  required String mimeType,
  bool openInNewTab = false,
}) {
  // No-op outside web.
}
