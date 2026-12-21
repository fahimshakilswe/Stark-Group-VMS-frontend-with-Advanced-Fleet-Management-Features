import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:stark_vms_frontend/core/constants/api_constants.dart';
import 'package:stark_vms_frontend/core/network/dio_client.dart';
import 'package:stark_vms_frontend/features/documents/data/datasources/document_api_service.dart';
import 'package:stark_vms_frontend/features/documents/data/models/vehicle_document_models.dart';

abstract class DocumentRemoteDataSource {
  Future<VehicleDocumentPageModel> getVehicleDocuments(
    int vehicleId, {
    String? documentType,
    String? status,
    String? expiryStatus,
    int page = 0,
    int size = 10,
    String sortBy = 'uploadedAt',
    String sortDir = 'desc',
  });

  Future<VehicleDocumentModel> getDocument(int vehicleId, int documentId);

  Future<VehicleDocumentModel> uploadDocument({
    required int vehicleId,
    required String documentType,
    String? issueDate,
    String? expiryDate,
    required String filename,
    required Uint8List bytes,
    required String contentType,
    void Function(int sent, int total)? onProgress,
  });

  Future<VehicleDocumentModel> updateDocument(
    int vehicleId,
    int documentId,
    VehicleDocumentUpdateRequestModel request,
  );

  Future<void> deleteDocument(int vehicleId, int documentId);

  Future<DownloadedBytes> downloadDocument(int vehicleId, int documentId);

  Future<VehicleDocumentPageModel> getDocuments({
    int? vehicleId,
    String? documentType,
    String? status,
    String? expiryStatus,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  });

  Future<VehicleDocumentPageModel> getExpiredDocuments({
    int? vehicleId,
    String? documentType,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  });

  Future<VehicleDocumentPageModel> getExpiringSoonDocuments({
    int? vehicleId,
    String? documentType,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  });

  Future<DocumentExpirySummaryModel> getGlobalExpirySummary();

  Future<DocumentExpirySummaryModel> getVehicleExpirySummary(int vehicleId);
}

class DownloadedBytes {
  final Uint8List bytes;
  final String filename;
  final String contentType;

  const DownloadedBytes({
    required this.bytes,
    required this.filename,
    required this.contentType,
  });
}

class DocumentRemoteDataSourceImpl implements DocumentRemoteDataSource {
  final DocumentApiService _apiService;
  final Dio _dio;

  DocumentRemoteDataSourceImpl(this._apiService, this._dio);

  String? _clean(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<VehicleDocumentPageModel> getVehicleDocuments(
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
      final response = await _apiService.getVehicleDocuments(
        vehicleId,
        documentType: _clean(documentType),
        status: _clean(status),
        expiryStatus: _clean(expiryStatus),
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      if (response.data == null) {
        throw Exception(response.message ?? 'Documents response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<VehicleDocumentModel> getDocument(int vehicleId, int documentId) async {
    try {
      final response = await _apiService.getDocument(vehicleId, documentId);
      if (response.data == null) {
        throw Exception(response.message ?? 'Document details response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<VehicleDocumentModel> uploadDocument({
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
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: filename,
          contentType: DioMediaType.parse(contentType),
        ),
      });

      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.vehicleDocuments(vehicleId),
        queryParameters: {
          'documentType': documentType,
          if (issueDate != null && issueDate.isNotEmpty) 'issueDate': issueDate,
          if (expiryDate != null && expiryDate.isNotEmpty)
            'expiryDate': expiryDate,
        },
        data: formData,
        onSendProgress: onProgress,
      );

      final body = response.data;
      if (body == null) {
        throw Exception('Failed to upload document');
      }
      final parsed = VehicleDocumentSingleApiResponse.fromJson(body);
      if (parsed.data == null) {
        throw Exception(parsed.message ?? 'Failed to upload document');
      }
      return parsed.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<VehicleDocumentModel> updateDocument(
    int vehicleId,
    int documentId,
    VehicleDocumentUpdateRequestModel request,
  ) async {
    try {
      final response =
          await _apiService.updateDocument(vehicleId, documentId, request);
      if (response.data == null) {
        throw Exception(response.message ?? 'Failed to update document');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<void> deleteDocument(int vehicleId, int documentId) async {
    try {
      await _apiService.deleteDocument(vehicleId, documentId);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<DownloadedBytes> downloadDocument(int vehicleId, int documentId) async {
    try {
      final response = await _dio.get<List<int>>(
        ApiConstants.vehicleDocumentDownload(vehicleId, documentId),
        options: Options(responseType: ResponseType.bytes),
      );

      final bytes = Uint8List.fromList(response.data ?? const []);
      final headers = response.headers;
      final contentType =
          headers.value(ApiConstants.contentTypeHeader) ?? 'application/octet-stream';
      final disposition = headers.value(ApiConstants.contentDispositionHeader) ??
          headers.value('Content-Disposition');
      final filename = _parseFilename(disposition) ?? 'document_$documentId';
      return DownloadedBytes(
        bytes: bytes,
        filename: filename,
        contentType: contentType.split(';').first.trim(),
      );
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  String? _parseFilename(String? contentDisposition) {
    if (contentDisposition == null || contentDisposition.isEmpty) return null;
    // Supports RFC 5987 filename*= and standard filename="..."
    final starMatch = RegExp(r"filename\*=(?:UTF-8'')?([^;]+)", caseSensitive: false)
        .firstMatch(contentDisposition);
    if (starMatch != null) {
      try {
        return Uri.decodeComponent(starMatch.group(1)!.trim().replaceAll('"', ''));
      } catch (_) {
        return starMatch.group(1)!.trim().replaceAll('"', '');
      }
    }
    final match = RegExp(r'filename="?([^";]+)"?', caseSensitive: false)
        .firstMatch(contentDisposition);
    if (match != null) {
      return match.group(1)!.trim();
    }
    return null;
  }

  @override
  Future<VehicleDocumentPageModel> getDocuments({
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
      final response = await _apiService.getDocuments(
        vehicleId: vehicleId,
        documentType: _clean(documentType),
        status: _clean(status),
        expiryStatus: _clean(expiryStatus),
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      if (response.data == null) {
        throw Exception(response.message ?? 'Documents response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<VehicleDocumentPageModel> getExpiredDocuments({
    int? vehicleId,
    String? documentType,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  }) async {
    try {
      final response = await _apiService.getExpiredDocuments(
        vehicleId: vehicleId,
        documentType: _clean(documentType),
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      if (response.data == null) {
        throw Exception(response.message ?? 'Expired documents response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<VehicleDocumentPageModel> getExpiringSoonDocuments({
    int? vehicleId,
    String? documentType,
    int page = 0,
    int size = 10,
    String sortBy = 'expiryDate',
    String sortDir = 'asc',
  }) async {
    try {
      final response = await _apiService.getExpiringSoonDocuments(
        vehicleId: vehicleId,
        documentType: _clean(documentType),
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      if (response.data == null) {
        throw Exception(
            response.message ?? 'Expiring soon documents response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<DocumentExpirySummaryModel> getGlobalExpirySummary() async {
    try {
      final response = await _apiService.getGlobalExpirySummary();
      if (response.data == null) {
        throw Exception(response.message ?? 'Expiry summary response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<DocumentExpirySummaryModel> getVehicleExpirySummary(int vehicleId) async {
    try {
      final response = await _apiService.getVehicleExpirySummary(vehicleId);
      if (response.data == null) {
        throw Exception(response.message ?? 'Vehicle expiry summary is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
