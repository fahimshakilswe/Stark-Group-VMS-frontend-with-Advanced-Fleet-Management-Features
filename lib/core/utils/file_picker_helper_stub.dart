import 'picked_file_data.dart';

/// Non-web fallback (the application targets Flutter Web).
Future<PickedFileData?> pickFileFromDevice({
  String accept = '.pdf,.jpg,.jpeg,.png',
}) async {
  return null;
}
