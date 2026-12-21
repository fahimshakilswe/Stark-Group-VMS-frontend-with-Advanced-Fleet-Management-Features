import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'picked_file_data.dart';

/// Opens the browser file dialog and reads the selected file into memory.
///
/// Cleans up the temporary DOM input and window listener once a file is
/// picked, the dialog is cancelled, or a timeout elapses.
Future<PickedFileData?> pickFileFromDevice({
  String accept = '.pdf,.jpg,.jpeg,.png',
}) {
  final completer = Completer<PickedFileData?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = accept
    ..style.display = 'none';

  bool hasChanged = false;
  bool cleanedUp = false;
  web.EventListener? focusListener;
  Timer? focusGraceTimer;
  Timer? safetyTimer;

  void cleanup() {
    if (cleanedUp) return;
    cleanedUp = true;
    focusGraceTimer?.cancel();
    safetyTimer?.cancel();
    if (focusListener != null) {
      web.window.removeEventListener('focus', focusListener);
    }
    input.remove();
  }

  void completeOnce(PickedFileData? value) {
    if (!completer.isCompleted) {
      completer.complete(value);
    }
    cleanup();
  }

  input.addEventListener(
    'change',
    ((web.Event _) {
      hasChanged = true;
      final files = input.files;
      if (files == null || files.length == 0) {
        completeOnce(null);
        return;
      }
      final file = files.item(0);
      if (file == null) {
        completeOnce(null);
        return;
      }
      file.arrayBuffer().toDart.then((buffer) {
        completeOnce(
          PickedFileData(
            name: file.name,
            bytes: buffer.toDart.asUint8List(),
            mimeType: file.type,
            size: file.size,
          ),
        );
      }).catchError((Object error) {
        completeOnce(null);
      });
    }).toJS,
  );

  // Detect cancellation when the window regains focus without a change event.
  focusListener = ((web.Event _) {
    focusGraceTimer?.cancel();
    focusGraceTimer = Timer(const Duration(milliseconds: 400), () {
      if (!hasChanged && !completer.isCompleted) {
        completeOnce(null);
      }
    });
  }).toJS;
  web.window.addEventListener('focus', focusListener);

  final body = web.document.body;
  body?.append(input);
  input.click();

  // Safety cleanup in case neither event fires.
  safetyTimer = Timer(const Duration(seconds: 120), () {
    if (!completer.isCompleted) {
      completeOnce(null);
    } else {
      cleanup();
    }
  });

  return completer.future;
}
