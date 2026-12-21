import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stark_vms_frontend/core/utils/picked_file_data.dart';
import 'package:stark_vms_frontend/features/documents/domain/entities/vehicle_document_entity.dart';
import 'package:stark_vms_frontend/features/documents/domain/enums/document_enums.dart';
import 'package:stark_vms_frontend/features/documents/domain/repositories/document_repository.dart';
import 'package:stark_vms_frontend/features/documents/domain/utils/document_file_utils.dart';
import 'package:stark_vms_frontend/features/documents/presentation/providers/document_providers.dart';
import 'package:stark_vms_frontend/features/documents/presentation/providers/registration_documents_provider.dart';

class _FakeDocumentRepository implements DocumentRepository {
  final List<Map<String, dynamic>> uploads = [];
  String? failFilename;

  @override
  Future<VehicleDocumentEntity> uploadDocument({
    required int vehicleId,
    required String documentType,
    String? issueDate,
    String? expiryDate,
    required String filename,
    required Uint8List bytes,
    required String contentType,
    void Function(int sent, int total)? onProgress,
  }) async {
    if (failFilename != null && filename == failFilename) {
      throw Exception('Simulated upload failure');
    }
    uploads.add({
      'vehicleId': vehicleId,
      'documentType': documentType,
      'issueDate': issueDate,
      'expiryDate': expiryDate,
      'filename': filename,
      'contentType': contentType,
    });
    onProgress?.call(bytes.length, bytes.length);
    return VehicleDocumentEntity(
      id: uploads.length,
      vehicleId: vehicleId,
      vehicleNumber: 'DHA-METRO-GA-11-1001',
      documentType: documentType,
      originalFilename: filename,
      storageReference: 'ref-$filename',
      contentType: contentType,
      fileSize: bytes.length,
      issueDate: issueDate,
      expiryDate: expiryDate,
      expiryStatus: 'VALID',
      status: 'ACTIVE',
    );
  }

  @override
  Future<VehicleDocumentEntity> getDocument(int vehicleId, int documentId) =>
      throw UnimplementedError();
  @override
  Future<VehicleDocumentPageEntity> getVehicleDocuments(int vehicleId,
          {String? documentType,
          String? status,
          String? expiryStatus,
          int page = 0,
          int size = 10,
          String sortBy = 'uploadedAt',
          String sortDir = 'desc'}) =>
      throw UnimplementedError();
  @override
  Future<VehicleDocumentEntity> updateDocument({
    required int vehicleId,
    required int documentId,
    String? documentType,
    String? originalFilename,
    String? issueDate,
    String? expiryDate,
    String? status,
  }) =>
      throw UnimplementedError();
  @override
  Future<void> deleteDocument(int vehicleId, int documentId) =>
      throw UnimplementedError();
  @override
  Future<DownloadedDocumentEntity> downloadDocument(int vehicleId, int documentId) =>
      throw UnimplementedError();
  @override
  Future<VehicleDocumentPageEntity> getDocuments({
    int? vehicleId,
    String? documentType,
    String? status,
    String? expiryStatus,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  }) =>
      throw UnimplementedError();
  @override
  Future<VehicleDocumentPageEntity> getExpiredDocuments({
    int? vehicleId,
    String? documentType,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  }) =>
      throw UnimplementedError();
  @override
  Future<VehicleDocumentPageEntity> getExpiringSoonDocuments({
    int? vehicleId,
    String? documentType,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  }) =>
      throw UnimplementedError();
  @override
  Future<DocumentExpirySummaryEntity> getGlobalExpirySummary() =>
      throw UnimplementedError();
  @override
  Future<DocumentExpirySummaryEntity> getVehicleExpirySummary(int vehicleId) =>
      throw UnimplementedError();
}

PickedFileData _file(String name, {int size = 128}) {
  return PickedFileData(
    name: name,
    bytes: Uint8List(size),
    mimeType: 'application/pdf',
    size: size,
  );
}

void main() {
  group('Document File Utilities', () {
    test('validates issue/expiry dates', () {
      final issue = DateTime(2026, 1, 10);
      final later = DateTime(2027, 1, 10);
      final earlier = DateTime(2025, 12, 31);
      expect(validateDocumentDates(issue, later), isNull);
      expect(validateDocumentDates(issue, null), isNull);
      expect(validateDocumentDates(null, issue), isNull);
      expect(validateDocumentDates(issue, earlier),
          'Expiry date cannot be before issue date.');
    });

    test('fileExtension extracts lowercase extension', () {
      expect(fileExtension('doc.PDF'), 'pdf');
      expect(fileExtension('photo.jpeg'), 'jpeg');
      expect(fileExtension('noext'), '');
    });
  });

  group('Registration Documents Provider', () {
    test('stages documents, validates them, and clears state', () {
      final fakeRepo = _FakeDocumentRepository();
      final container = ProviderContainer(
        overrides: [documentRepositoryProvider.overrideWithValue(fakeRepo)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(registrationDocumentsProvider.notifier);
      expect(container.read(registrationDocumentsProvider).hasDocuments, isFalse);

      // Valid document
      expect(
        notifier.addDocument(
          documentType: DocumentType.REGISTRATION,
          file: _file('registration.pdf'),
          issueDate: DateTime(2026, 1, 1),
          expiryDate: DateTime(2027, 1, 1),
        ),
        isNull,
      );
      expect(container.read(registrationDocumentsProvider).documents.length, 1);

      // Invalid date order rejected
      expect(
        notifier.addDocument(
          documentType: DocumentType.INSURANCE,
          file: _file('insurance.pdf'),
          issueDate: DateTime(2026, 6, 1),
          expiryDate: DateTime(2026, 1, 1),
        ),
        'Expiry date cannot be before issue date.',
      );

      // Unsupported extension rejected
      expect(
        notifier.addDocument(
          documentType: DocumentType.OTHER,
          file: _file('notes.txt'),
        ),
        contains('Unsupported'),
      );

      // Remove document
      final id = container.read(registrationDocumentsProvider).documents.first.id;
      notifier.removeDocument(id);
      expect(container.read(registrationDocumentsProvider).documents, isEmpty);

      // Re-add and clear
      notifier.addDocument(
        documentType: DocumentType.INSURANCE,
        file: _file('insurance.pdf'),
      );
      expect(container.read(registrationDocumentsProvider).documents.length, 1);
      notifier.clear();
      expect(container.read(registrationDocumentsProvider).documents, isEmpty);
    });

    test('uploadAll uploads staged documents and reports failures', () async {
      final fakeRepo = _FakeDocumentRepository()
        ..failFilename = 'broken.pdf';
      final container = ProviderContainer(
        overrides: [documentRepositoryProvider.overrideWithValue(fakeRepo)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(registrationDocumentsProvider.notifier);
      notifier.addDocument(
        documentType: DocumentType.REGISTRATION,
        file: _file('registration.pdf'),
        issueDate: DateTime(2026, 1, 1),
        expiryDate: DateTime(2027, 1, 1),
      );
      notifier.addDocument(
        documentType: DocumentType.INSURANCE,
        file: _file('broken.pdf'),
      );
      notifier.addDocument(
        documentType: DocumentType.TAX_TOKEN,
        file: _file('tax_token.pdf'),
      );

      final result = await notifier.uploadAll(42);
      expect(result.uploaded, 2);
      expect(result.failed, 1);
      expect(result.hasFailures, isTrue);
      expect(result.errors.single, contains('broken.pdf'));

      expect(fakeRepo.uploads.length, 2);
      expect(fakeRepo.uploads[0]['vehicleId'], 42);
      expect(fakeRepo.uploads[0]['documentType'], 'REGISTRATION');
      expect(fakeRepo.uploads[0]['issueDate'], '2026-01-01');
      expect(fakeRepo.uploads[0]['expiryDate'], '2027-01-01');
      expect(fakeRepo.uploads[1]['documentType'], 'TAX_TOKEN');
    });
  });
}
