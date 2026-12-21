import 'package:dio/dio.dart';
import 'package:stark_vms_frontend/core/network/dio_client.dart';
import 'package:stark_vms_frontend/features/vehicles/data/datasources/vehicle_api_service.dart';
import 'package:stark_vms_frontend/features/vehicles/data/models/vehicle_model.dart';
import 'package:stark_vms_frontend/features/vehicles/data/models/vehicle_page_response_model.dart';
import 'package:stark_vms_frontend/features/vehicles/data/models/vehicle_request_model.dart';
import 'package:stark_vms_frontend/features/vehicles/data/models/vehicle_status_update_request.dart';

abstract class VehicleRemoteDataSource {
  Future<VehiclePageResponseModel> getVehicles({
    int page = 0,
    int size = 10,
    String sortBy = 'createdAt',
    String sortDir = 'desc',
    String? search,
    String? vehicleType,
    String? brand,
    String? model,
    String? fuelType,
    String? status,
    String? color,
    String? driverPhone,
    int? minYear,
    int? maxYear,
  });

  Future<VehicleModel> getVehicleById(int id);
  Future<VehicleModel> createVehicle(VehicleRequestModel request);
  Future<VehicleModel> updateVehicle(int id, VehicleRequestModel request);
  Future<void> deleteVehicle(int id);
  Future<VehicleModel> updateVehicleStatus(int id, String status);
}

class VehicleRemoteDataSourceImpl implements VehicleRemoteDataSource {
  final VehicleApiService _apiService;

  VehicleRemoteDataSourceImpl(this._apiService);

  String? _cleanParam(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<VehiclePageResponseModel> getVehicles({
    int page = 0,
    int size = 10,
    String sortBy = 'createdAt',
    String sortDir = 'desc',
    String? search,
    String? vehicleType,
    String? brand,
    String? model,
    String? fuelType,
    String? status,
    String? color,
    String? driverPhone,
    int? minYear,
    int? maxYear,
  }) async {
    try {
      final response = await _apiService.getVehicles(
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
        search: _cleanParam(search),
        vehicleType: _cleanParam(vehicleType),
        brand: _cleanParam(brand),
        model: _cleanParam(model),
        fuelType: _cleanParam(fuelType),
        status: _cleanParam(status),
        color: _cleanParam(color),
        driverPhone: _cleanParam(driverPhone),
        minYear: minYear,
        maxYear: maxYear,
      );

      if (response.data == null) {
        throw Exception(response.message ?? 'Vehicle list response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<VehicleModel> getVehicleById(int id) async {
    try {
      final response = await _apiService.getVehicleById(id);
      if (response.data == null) {
        throw Exception(response.message ?? 'Vehicle details response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<VehicleModel> createVehicle(VehicleRequestModel request) async {
    try {
      final response = await _apiService.createVehicle(request);
      if (response.data == null) {
        throw Exception(response.message ?? 'Failed to create vehicle');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<VehicleModel> updateVehicle(int id, VehicleRequestModel request) async {
    try {
      final response = await _apiService.updateVehicle(id, request);
      if (response.data == null) {
        throw Exception(response.message ?? 'Failed to update vehicle');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<void> deleteVehicle(int id) async {
    try {
      await _apiService.deleteVehicle(id);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<VehicleModel> updateVehicleStatus(int id, String status) async {
    try {
      final response = await _apiService.updateVehicleStatus(
        id,
        VehicleStatusUpdateRequest(status: status),
      );
      if (response.data == null) {
        throw Exception(response.message ?? 'Failed to update vehicle status');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
