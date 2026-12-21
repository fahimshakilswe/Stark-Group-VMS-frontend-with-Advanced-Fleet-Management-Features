import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/error/failures.dart';
import 'package:stark_vms_frontend/core/utils/formatters.dart';
import 'package:stark_vms_frontend/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:stark_vms_frontend/features/documents/domain/enums/document_enums.dart';
import 'package:stark_vms_frontend/features/documents/presentation/providers/document_providers.dart';
import 'package:stark_vms_frontend/features/documents/domain/utils/document_file_utils.dart';
import 'package:stark_vms_frontend/core/utils/picked_file_data.dart';

/// A document chosen while registering a vehicle, kept in memory only until
/// the vehicle is created and its documents can be uploaded.
class PendingVehicleDocument {
  final String id;
  final DocumentType documentType;
  final String filename;
  final String mimeType;
  final int fileSize;
  final Uint8List bytes;
  final DateTime? issueDate;
  final DateTime? expiryDate;

  const PendingVehicleDocument({
    required this.id,
    required this.documentType,
    required this.filename,
    required this.mimeType,
    required this.fileSize,
    required this.bytes,
    this.issueDate,
    this.expiryDate,
  });
}

class RegistrationDocumentsState {
  final List<PendingVehicleDocument> documents;
  final bool isUploading;
  final int uploadedCount;
  final double progress;

  const RegistrationDocumentsState({
    this.documents = const [],
    this.isUploading = false,
    this.uploadedCount = 0,
    this.progress = 0,
  });

  bool get hasDocuments => documents.isNotEmpty;

  RegistrationDocumentsState copyWith({
    List<PendingVehicleDocument>? documents,
    bool? isUploading,
    int? uploadedCount,
    double? progress,
  }) {
    return RegistrationDocumentsState(
      documents: documents ?? this.documents,
      isUploading: isUploading ?? this.isUploading,
      uploadedCount: uploadedCount ?? this.uploadedCount,
      progress: progress ?? this.progress,
    );
  }
}

class DocumentUploadBatchResult {
  final int uploaded;
  final int failed;
  final List<String> errors;

  const DocumentUploadBatchResult({
    required this.uploaded,
    required this.failed,
    this.errors = const [],
  });

  bool get hasFailures => failed > 0;
}

/// Holds documents staged for a new vehicle. Auto-disposed so staged file
/// bytes are released when the Register Vehicle screen is closed.
final registrationDocumentsProvider = NotifierProvider.autoDispose<
    RegistrationDocumentsNotifier, RegistrationDocumentsState>(
  RegistrationDocumentsNotifier.new,
);

class RegistrationDocumentsNotifier
    extends Notifier<RegistrationDocumentsState> {
  int _nextId = 1;

  @override
  RegistrationDocumentsState build() => const RegistrationDocumentsState();

  /// Stages a picked file; returns a validation error when invalid.
  String? addDocument({
    required DocumentType documentType,
    required PickedFileData file,
    DateTime? issueDate,
    DateTime? expiryDate,
  }) {
    final fileError = validatePickedFile(file);
    if (fileError != null) return fileError;
    final dateError = validateDocumentDates(issueDate, expiryDate);
    if (dateError != null) return dateError;
    if (state.isUploading) return 'Documents are currently uploading.';

    final pending = PendingVehicleDocument(
      id: 'doc-${_nextId++}',
      documentType: documentType,
      filename: file.name,
      mimeType: detectDocumentMimeType(file),
      fileSize: file.size,
      bytes: file.bytes,
      issueDate: issueDate,
      expiryDate: expiryDate,
    );
    state = state.copyWith(documents: List.unmodifiable([...state.documents, pending]));
    return null;
  }

  void removeDocument(String id) {
    if (state.isUploading) return;
    final next = state.documents.where((d) => d.id != id).toList();
    state = state.copyWith(documents: List.unmodifiable(next));
  }

  void clear() {
    if (state.isUploading) return;
    if (state.documents.isEmpty &&
        !state.isUploading &&
        state.uploadedCount == 0 &&
        state.progress == 0) {
      return;
    }
    state = const RegistrationDocumentsState();
  }

  /// Uploads all staged documents to [vehicleId] sequentially, reporting
  /// batch progress. Successful uploads do not block remaining documents.
  Future<DocumentUploadBatchResult> uploadAll(int vehicleId) async {
    final pending = List<PendingVehicleDocument>.of(state.documents);
    if (pending.isEmpty) {
      return const DocumentUploadBatchResult(uploaded: 0, failed: 0);
    }
    if (state.isUploading) {
      return const DocumentUploadBatchResult(
        uploaded: 0,
        failed: 0,
        errors: ['An upload is already in progress.'],
      );
    }

    state = state.copyWith(
      isUploading: true,
      uploadedCount: 0,
      progress: 0,
    );

    final errors = <String>[];
    var uploaded = 0;
    final repo = ref.read(documentRepositoryProvider);
    final total = pending.length;

    for (var i = 0; i < total; i++) {
      final doc = pending[i];
      if (!ref.mounted) break;
      try {
        await repo.uploadDocument(
          vehicleId: vehicleId,
          documentType: doc.documentType.name,
          issueDate:
              doc.issueDate != null ? Formatters.formatApiDate(doc.issueDate!) : null,
          expiryDate:
              doc.expiryDate != null ? Formatters.formatApiDate(doc.expiryDate!) : null,
          filename: doc.filename,
          bytes: doc.bytes,
          contentType: doc.mimeType,
          onProgress: (sent, totalBytes) {
            if (!ref.mounted || totalBytes <= 0) return;
            final fraction = (sent / totalBytes).clamp(0.0, 1.0);
            state = state.copyWith(
              progress: ((i + fraction) / total).clamp(0.0, 1.0),
            );
          },
        );
        uploaded++;
      } on Failure catch (f) {
        errors.add('${doc.filename}: ${f.message}');
      } catch (_) {
        errors.add('${doc.filename}: Upload failed');
      }
      if (!ref.mounted) break;
      state = state.copyWith(
        uploadedCount: uploaded,
        progress: ((i + 1) / total).clamp(0.0, 1.0),
      );
    }

    if (ref.mounted) {
      // Release staged bytes regardless of outcome; caller reports results.
      state = const RegistrationDocumentsState();
      if (uploaded > 0) {
        ref.invalidate(dashboardSummaryProvider);
      }
    }

    return DocumentUploadBatchResult(
      uploaded: uploaded,
      failed: errors.length,
      errors: errors,
    );
  }
}
