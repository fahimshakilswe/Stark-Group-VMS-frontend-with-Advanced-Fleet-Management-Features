import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Downloads the provided bytes as a file, or opens them in a new browser tab.
void downloadOrOpenBytes({
  required Uint8List bytes,
  required String filename,
  required String mimeType,
  bool openInNewTab = false,
}) {
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(
      type: mimeType.isEmpty ? 'application/octet-stream' : mimeType,
    ),
  );
  final objectUrl = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = objectUrl
    ..target = openInNewTab ? '_blank' : '_self';
  if (!openInNewTab) {
    anchor.download = filename;
  }
  anchor.style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  Future<void>.delayed(const Duration(seconds: 2), () {
    web.URL.revokeObjectURL(objectUrl);
  });
}
