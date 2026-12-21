import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:stark_vms_frontend/core/constants/api_constants.dart';
import 'package:stark_vms_frontend/features/maintenance/data/models/maintenance_models.dart';

part 'maintenance_api_service.g.dart';

@RestApi()
abstract class MaintenanceApiService {
  factory MaintenanceApiService(Dio dio, {String baseUrl}) =
      _MaintenanceApiService;

  @POST('${ApiConstants.vehicles}/{vehicleId}/maintenance')
  Future<MaintenanceRecordSingleApiResponse> createMaintenance(
    @Path('vehicleId') int vehicleId,
    @Body() MaintenanceRecordRequestModel request,
  );

  @GET('${ApiConstants.vehicles}/{vehicleId}/maintenance')
  Future<MaintenanceRecordPageApiResponse> listMaintenance(
    @Path('vehicleId') int vehicleId, {
    @Query('maintenanceType') String? maintenanceType,
    @Query('fromDate') String? fromDate,
    @Query('toDate') String? toDate,
    @Query('page') int page = 0,
    @Query('size') int size = 10,
    @Query('sortBy') String sortBy = 'serviceDate',
    @Query('sortDir') String sortDir = 'desc',
  });

  @GET('${ApiConstants.vehicles}/{vehicleId}/maintenance/{maintenanceId}')
  Future<MaintenanceRecordSingleApiResponse> getMaintenance(
    @Path('vehicleId') int vehicleId,
    @Path('maintenanceId') int maintenanceId,
  );

  @PUT('${ApiConstants.vehicles}/{vehicleId}/maintenance/{maintenanceId}')
  Future<MaintenanceRecordSingleApiResponse> updateMaintenance(
    @Path('vehicleId') int vehicleId,
    @Path('maintenanceId') int maintenanceId,
    @Body() MaintenanceRecordRequestModel request,
  );

  @DELETE('${ApiConstants.vehicles}/{vehicleId}/maintenance/{maintenanceId}')
  Future<MaintenanceActionResponse> deleteMaintenance(
    @Path('vehicleId') int vehicleId,
    @Path('maintenanceId') int maintenanceId,
  );

  @GET('${ApiConstants.vehicles}/{vehicleId}/maintenance/history')
  Future<MaintenanceHistoryApiResponse> getMaintenanceHistory(
    @Path('vehicleId') int vehicleId, {
    @Query('maintenanceType') String? maintenanceType,
    @Query('fromDate') String? fromDate,
    @Query('toDate') String? toDate,
    @Query('page') int page = 0,
    @Query('size') int size = 10,
    @Query('sortBy') String sortBy = 'serviceDate',
    @Query('sortDir') String sortDir = 'desc',
  });
}
