import 'package:stark_vms_frontend/core/utils/picked_file_data.dart';

/// Maximum upload size matching the backend default (10 MB).
const int kMaxDocumentBytes = 10 * 1024 * 1024;

/// Extensions accepted by the backend document upload endpoint.
const List<String> kAllowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

const Map<String, String> _extensionMimeTypes = {
  'pdf': 'application/pdf',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
};

/// Extracts the lowercase file extension from a filename (without the dot).
String fileExtension(String filename) {
  final dot = filename.lastIndexOf('.');
  return dot >= 0 ? filename.substring(dot + 1).toLowerCase() : '';
}

/// Client-side pre-validation mirroring backend upload rules.
String? validatePickedFile(PickedFileData? file) {
  if (file == null) return 'Please select a document file.';
  if (file.bytes.isEmpty) return 'Selected file is empty.';
  if (file.size > kMaxDocumentBytes) {
    return 'File exceeds maximum allowed size of 10 MB.';
  }
  final ext = fileExtension(file.name);
  if (!kAllowedExtensions.contains(ext)) {
    return 'Unsupported file type. Allowed types: PDF, JPG, PNG.';
  }
  return null;
}

/// Validates optional issue/expiry dates for document metadata.
String? validateDocumentDates(DateTime? issueDate, DateTime? expiryDate) {
  if (issueDate != null &&
      expiryDate != null &&
      expiryDate.isBefore(issueDate)) {
    return 'Expiry date cannot be before issue date.';
  }
  return null;
}

/// Resolves the MIME type sent to the backend for a picked document file.
String detectDocumentMimeType(PickedFileData file) {
  final ext = fileExtension(file.name);
  return _extensionMimeTypes[ext] ??
      (file.mimeType.isNotEmpty ? file.mimeType : 'application/octet-stream');
}
