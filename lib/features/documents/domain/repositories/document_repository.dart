import 'dart:typed_data';

import 'package:stark_vms_frontend/features/documents/domain/entities/vehicle_document_entity.dart';

abstract class DocumentRepository {
  Future<VehicleDocumentPageEntity> getVehicleDocuments(
    int vehicleId, {
    String? documentType,
    String? status,
    String? expiryStatus,
    int page = 0,
    int size = 10,
    String sortBy = 'uploadedAt',
    String sortDir = 'desc',
  });

  Future<VehicleDocumentEntity> getDocument(int vehicleId, int documentId);

  Future<VehicleDocumentEntity> uploadDocument({
    required int vehicleId,
    required String documentType,
    String? issueDate,
    String? expiryDate,
    required String filename,
    required Uint8List bytes,
    required String contentType,
    void Function(int sent, int total)? onProgress,
  });

  Future<VehicleDocumentEntity> updateDocument({
    required int vehicleId,
    required int documentId,
    String? documentType,
    String? originalFilename,
    String? issueDate,
    String? expiryDate,
    String? status,
  });

  Future<void> deleteDocument(int vehicleId, int documentId);

  Future<DownloadedDocumentEntity> downloadDocument(
      int vehicleId, int documentId);

  Future<VehicleDocumentPageEntity> getDocuments({
    int? vehicleId,
    String? documentType,
    String? status,
    String? expiryStatus,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  });

  Future<VehicleDocumentPageEntity> getExpiredDocuments({
    int? vehicleId,
    String? documentType,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  });

  Future<VehicleDocumentPageEntity> getExpiringSoonDocuments({
    int? vehicleId,
    String? documentType,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  });

  Future<DocumentExpirySummaryEntity> getGlobalExpirySummary();

  Future<DocumentExpirySummaryEntity> getVehicleExpirySummary(int vehicleId);
}
