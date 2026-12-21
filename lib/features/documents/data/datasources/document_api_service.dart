import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:stark_vms_frontend/core/constants/api_constants.dart';
import 'package:stark_vms_frontend/features/documents/data/models/vehicle_document_models.dart';

part 'document_api_service.g.dart';

@RestApi()
abstract class DocumentApiService {
  factory DocumentApiService(Dio dio, {String baseUrl}) = _DocumentApiService;

  @GET('${ApiConstants.vehicles}/{vehicleId}/documents')
  Future<VehicleDocumentPageApiResponse> getVehicleDocuments(
    @Path('vehicleId') int vehicleId, {
    @Query('documentType') String? documentType,
    @Query('status') String? status,
    @Query('expiryStatus') String? expiryStatus,
    @Query('page') int page = 0,
    @Query('size') int size = 10,
    @Query('sortBy') String sortBy = 'uploadedAt',
    @Query('sortDir') String sortDir = 'desc',
  });

  @GET('${ApiConstants.vehicles}/{vehicleId}/documents/{documentId}')
  Future<VehicleDocumentSingleApiResponse> getDocument(
    @Path('vehicleId') int vehicleId,
    @Path('documentId') int documentId,
  );

  @PATCH('${ApiConstants.vehicles}/{vehicleId}/documents/{documentId}')
  Future<VehicleDocumentSingleApiResponse> updateDocument(
    @Path('vehicleId') int vehicleId,
    @Path('documentId') int documentId,
    @Body() VehicleDocumentUpdateRequestModel request,
  );

  @DELETE('${ApiConstants.vehicles}/{vehicleId}/documents/{documentId}')
  Future<VehicleDocumentActionResponse> deleteDocument(
    @Path('vehicleId') int vehicleId,
    @Path('documentId') int documentId,
  );

  @GET(ApiConstants.documents)
  Future<VehicleDocumentPageApiResponse> getDocuments({
    @Query('vehicleId') int? vehicleId,
    @Query('documentType') String? documentType,
    @Query('status') String? status,
    @Query('expiryStatus') String? expiryStatus,
    @Query('page') int page = 0,
    @Query('size') int size = 10,
    @Query('sortBy') String sortBy = 'expiryDate',
    @Query('sortDir') String sortDir = 'asc',
  });

  @GET(ApiConstants.expiredDocuments)
  Future<VehicleDocumentPageApiResponse> getExpiredDocuments({
    @Query('vehicleId') int? vehicleId,
    @Query('documentType') String? documentType,
    @Query('page') int page = 0,
    @Query('size') int size = 10,
    @Query('sortBy') String sortBy = 'expiryDate',
    @Query('sortDir') String sortDir = 'asc',
  });

  @GET(ApiConstants.expiringSoonDocuments)
  Future<VehicleDocumentPageApiResponse> getExpiringSoonDocuments({
    @Query('vehicleId') int? vehicleId,
    @Query('documentType') String? documentType,
    @Query('page') int page = 0,
    @Query('size') int size = 10,
    @Query('sortBy') String sortBy = 'expiryDate',
    @Query('sortDir') String sortDir = 'asc',
  });

  @GET(ApiConstants.documentExpirySummary)
  Future<DocumentExpirySummaryApiResponse> getGlobalExpirySummary();

  @GET('${ApiConstants.vehicles}/{vehicleId}/documents/expiry-summary')
  Future<DocumentExpirySummaryApiResponse> getVehicleExpirySummary(
    @Path('vehicleId') int vehicleId,
  );
}
