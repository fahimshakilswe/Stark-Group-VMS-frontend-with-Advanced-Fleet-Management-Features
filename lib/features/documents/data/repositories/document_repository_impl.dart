import 'dart:typed_data';

import 'package:stark_vms_frontend/core/error/exceptions.dart';
import 'package:stark_vms_frontend/core/error/failures.dart';
import 'package:stark_vms_frontend/features/documents/data/datasources/document_remote_datasource.dart';
import 'package:stark_vms_frontend/features/documents/data/models/vehicle_document_models.dart';
import 'package:stark_vms_frontend/features/documents/domain/entities/vehicle_document_entity.dart';
import 'package:stark_vms_frontend/features/documents/domain/repositories/document_repository.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  final DocumentRemoteDataSource _remoteDataSource;

  DocumentRepositoryImpl(this._remoteDataSource);

  @override
  Future<VehicleDocumentPageEntity> getVehicleDocuments(
    int vehicleId, {
    String? documentType,
    String? status,
    String? expiryStatus,
    int page = 0,
    int size = 10,
    String sortBy = 'uploadedAt',
    String sortDir = 'desc',
  }) async {
    try {
      final model = await _remoteDataSource.getVehicleDocuments(
        vehicleId,
        documentType: documentType,
        status: status,
        expiryStatus: expiryStatus,
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<VehicleDocumentEntity> getDocument(int vehicleId, int documentId) async {
    try {
      final model =
          await _remoteDataSource.getDocument(vehicleId, documentId);
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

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
    try {
      final model = await _remoteDataSource.uploadDocument(
        vehicleId: vehicleId,
        documentType: documentType,
        issueDate: issueDate,
        expiryDate: expiryDate,
        filename: filename,
        bytes: bytes,
        contentType: contentType,
        onProgress: onProgress,
      );
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<VehicleDocumentEntity> updateDocument({
    required int vehicleId,
    required int documentId,
    String? documentType,
    String? originalFilename,
    String? issueDate,
    String? expiryDate,
    String? status,
  }) async {
    try {
      final model = await _remoteDataSource.updateDocument(
        vehicleId,
        documentId,
        VehicleDocumentUpdateRequestModel(
          documentType: documentType,
          originalFilename: originalFilename,
          issueDate: issueDate,
          expiryDate: expiryDate,
          status: status,
        ),
      );
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<void> deleteDocument(int vehicleId, int documentId) async {
    try {
      await _remoteDataSource.deleteDocument(vehicleId, documentId);
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<DownloadedDocumentEntity> downloadDocument(
      int vehicleId, int documentId) async {
    try {
      final result =
          await _remoteDataSource.downloadDocument(vehicleId, documentId);
      return DownloadedDocumentEntity(
        bytes: result.bytes,
        filename: result.filename,
        contentType: result.contentType,
      );
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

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
  }) async {
    try {
      final model = await _remoteDataSource.getDocuments(
        vehicleId: vehicleId,
        documentType: documentType,
        status: status,
        expiryStatus: expiryStatus,
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<VehicleDocumentPageEntity> getExpiredDocuments({
    int? vehicleId,
    String? documentType,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  }) async {
    try {
      final model = await _remoteDataSource.getExpiredDocuments(
        vehicleId: vehicleId,
        documentType: documentType,
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<VehicleDocumentPageEntity> getExpiringSoonDocuments({
    int? vehicleId,
    String? documentType,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  }) async {
    try {
      final model = await _remoteDataSource.getExpiringSoonDocuments(
        vehicleId: vehicleId,
        documentType: documentType,
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<DocumentExpirySummaryEntity> getGlobalExpirySummary() async {
    try {
      final model = await _remoteDataSource.getGlobalExpirySummary();
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<DocumentExpirySummaryEntity> getVehicleExpirySummary(int vehicleId) async {
    try {
      final model = await _remoteDataSource.getVehicleExpirySummary(vehicleId);
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  Failure _map(AppException e) {
    if (e is ValidationException) {
      return ValidationFailure(
        message: e.message,
        errors: e.errors,
        statusCode: e.statusCode,
        errorResponse: e.errorResponse,
      );
    } else if (e is ConflictException) {
      return ConflictFailure(
        message: e.message,
        statusCode: e.statusCode,
        errorResponse: e.errorResponse,
      );
    } else if (e is NotFoundException) {
      return NotFoundFailure(
        message: e.message,
        statusCode: e.statusCode,
        errorResponse: e.errorResponse,
      );
    } else if (e is UnauthorizedException) {
      return AuthFailure(
        message: e.message,
        statusCode: e.statusCode,
        errorResponse: e.errorResponse,
      );
    } else if (e is NetworkException) {
      return NetworkFailure(
        message: e.message,
        statusCode: e.statusCode,
      );
    }
    return ServerFailure(
      message: e.message,
      statusCode: e.statusCode,
      errorResponse: e.errorResponse,
    );
  }
}
