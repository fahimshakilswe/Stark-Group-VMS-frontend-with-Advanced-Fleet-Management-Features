import 'package:dio/dio.dart';
import 'package:stark_vms_frontend/core/network/dio_client.dart';
import 'package:stark_vms_frontend/features/drivers/data/datasources/driver_api_service.dart';
import 'package:stark_vms_frontend/features/drivers/data/models/driver_models.dart';
import 'package:stark_vms_frontend/features/vehicles/data/models/vehicle_model.dart';

abstract class DriverRemoteDataSource {
  Future<DriverModel> createDriver(DriverRequestModel request);
  Future<DriverPageModel> getDrivers({
    String? search,
    String? status,
    int page = 0,
    int size = 10,
    String sortBy = 'createdAt',
    String sortDir = 'desc',
  });
  Future<DriverModel> getDriver(int id);
  Future<DriverModel> updateDriver(int id, DriverRequestModel request);
  Future<void> deleteDriver(int id);
  Future<List<VehicleModel>> getDriverVehicles(int driverId);

  Future<DriverAssignmentModel> assignDriver(
      int vehicleId, DriverAssignmentRequestModel request);
  Future<DriverAssignmentModel> changeDriver(
      int vehicleId, DriverAssignmentRequestModel request);
  Future<void> removeDriver(int vehicleId);
  Future<DriverAssignmentModel?> getCurrentAssignment(int vehicleId);
  Future<List<DriverAssignmentModel>> getAssignmentHistory(int vehicleId);
}

class DriverRemoteDataSourceImpl implements DriverRemoteDataSource {
  final DriverApiService _apiService;

  DriverRemoteDataSourceImpl(this._apiService);

  String? _clean(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<DriverModel> createDriver(DriverRequestModel request) async {
    try {
      final response = await _apiService.createDriver(request);
      if (response.data == null) {
        throw Exception(response.message ?? 'Failed to create driver');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<DriverPageModel> getDrivers({
    String? search,
    String? status,
    int page = 0,
    int size = 10,
    String sortBy = 'createdAt',
    String sortDir = 'desc',
  }) async {
    try {
      final response = await _apiService.getDrivers(
        search: _clean(search),
        status: _clean(status),
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      if (response.data == null) {
        throw Exception(response.message ?? 'Drivers response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<DriverModel> getDriver(int id) async {
    try {
      final response = await _apiService.getDriver(id);
      if (response.data == null) {
        throw Exception(response.message ?? 'Driver response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<DriverModel> updateDriver(int id, DriverRequestModel request) async {
    try {
      final response = await _apiService.updateDriver(id, request);
      if (response.data == null) {
        throw Exception(response.message ?? 'Failed to update driver');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<void> deleteDriver(int id) async {
    try {
      await _apiService.deleteDriver(id);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<List<VehicleModel>> getDriverVehicles(int driverId) async {
    try {
      final response = await _apiService.getDriverVehicles(driverId);
      return response.data ?? const [];
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<DriverAssignmentModel> assignDriver(
      int vehicleId, DriverAssignmentRequestModel request) async {
    try {
      final response = await _apiService.assignDriver(vehicleId, request);
      if (response.data == null) {
        throw Exception(response.message ?? 'Failed to assign driver');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<DriverAssignmentModel> changeDriver(
      int vehicleId, DriverAssignmentRequestModel request) async {
    try {
      final response = await _apiService.changeDriver(vehicleId, request);
      if (response.data == null) {
        throw Exception(response.message ?? 'Failed to change driver');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<void> removeDriver(int vehicleId) async {
    try {
      await _apiService.removeDriver(vehicleId);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<DriverAssignmentModel?> getCurrentAssignment(int vehicleId) async {
    try {
      final response = await _apiService.getCurrentAssignment(vehicleId);
      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      throw handleDioError(e);
    }
  }

  @override
  Future<List<DriverAssignmentModel>> getAssignmentHistory(int vehicleId) async {
    try {
      final response = await _apiService.getAssignmentHistory(vehicleId);
      return response.data ?? const [];
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
