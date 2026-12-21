import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:stark_vms_frontend/core/constants/api_constants.dart';
import 'package:stark_vms_frontend/features/drivers/data/models/driver_models.dart';

part 'driver_api_service.g.dart';

@RestApi()
abstract class DriverApiService {
  factory DriverApiService(Dio dio, {String baseUrl}) = _DriverApiService;

  @POST(ApiConstants.drivers)
  Future<DriverSingleApiResponse> createDriver(
    @Body() DriverRequestModel request,
  );

  @GET(ApiConstants.drivers)
  Future<DriverPageApiResponse> getDrivers({
    @Query('search') String? search,
    @Query('status') String? status,
    @Query('page') int page = 0,
    @Query('size') int size = 10,
    @Query('sortBy') String sortBy = 'createdAt',
    @Query('sortDir') String sortDir = 'desc',
  });

  @GET('${ApiConstants.drivers}/{id}')
  Future<DriverSingleApiResponse> getDriver(@Path('id') int id);

  @PUT('${ApiConstants.drivers}/{id}')
  Future<DriverSingleApiResponse> updateDriver(
    @Path('id') int id,
    @Body() DriverRequestModel request,
  );

  @DELETE('${ApiConstants.drivers}/{id}')
  Future<DriverActionResponse> deleteDriver(@Path('id') int id);

  @GET('${ApiConstants.drivers}/{driverId}/vehicles')
  Future<DriverVehiclesApiResponse> getDriverVehicles(
    @Path('driverId') int driverId,
  );

  // Assignment endpoints (nested under vehicle)
  @POST('${ApiConstants.vehicles}/{vehicleId}/driver-assignment')
  Future<DriverAssignmentSingleApiResponse> assignDriver(
    @Path('vehicleId') int vehicleId,
    @Body() DriverAssignmentRequestModel request,
  );

  @PUT('${ApiConstants.vehicles}/{vehicleId}/driver-assignment')
  Future<DriverAssignmentSingleApiResponse> changeDriver(
    @Path('vehicleId') int vehicleId,
    @Body() DriverAssignmentRequestModel request,
  );

  @DELETE('${ApiConstants.vehicles}/{vehicleId}/driver-assignment')
  Future<DriverActionResponse> removeDriver(@Path('vehicleId') int vehicleId);

  @GET('${ApiConstants.vehicles}/{vehicleId}/driver-assignment')
  Future<DriverAssignmentSingleApiResponse> getCurrentAssignment(
    @Path('vehicleId') int vehicleId,
  );

  @GET('${ApiConstants.vehicles}/{vehicleId}/driver-assignment/history')
  Future<DriverAssignmentListApiResponse> getAssignmentHistory(
    @Path('vehicleId') int vehicleId,
  );
}
