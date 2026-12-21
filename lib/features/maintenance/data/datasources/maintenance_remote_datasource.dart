import 'package:dio/dio.dart';
import 'package:stark_vms_frontend/core/network/dio_client.dart';
import 'package:stark_vms_frontend/features/maintenance/data/datasources/maintenance_api_service.dart';
import 'package:stark_vms_frontend/features/maintenance/data/models/maintenance_models.dart';

abstract class MaintenanceRemoteDataSource {
  Future<MaintenanceRecordModel> createMaintenance(
    int vehicleId,
    MaintenanceRecordRequestModel request,
  );

  Future<MaintenanceRecordPageModel> listMaintenance(
    int vehicleId, {
    String? maintenanceType,
    String? fromDate,
    String? toDate,
    int page = 0,
    int size = 10,
    String sortBy = 'serviceDate',
    String sortDir = 'desc',
  });

  Future<MaintenanceRecordModel> getMaintenance(
      int vehicleId, int maintenanceId);

  Future<MaintenanceRecordModel> updateMaintenance(
    int vehicleId,
    int maintenanceId,
    MaintenanceRecordRequestModel request,
  );

  Future<void> deleteMaintenance(int vehicleId, int maintenanceId);

  Future<MaintenanceHistoryModel> getMaintenanceHistory(
    int vehicleId, {
    String? maintenanceType,
    String? fromDate,
    String? toDate,
    int page = 0,
    int size = 10,
    String sortBy = 'serviceDate',
    String sortDir = 'desc',
  });
}

class MaintenanceRemoteDataSourceImpl implements MaintenanceRemoteDataSource {
  final MaintenanceApiService _apiService;

  MaintenanceRemoteDataSourceImpl(this._apiService);

  String? _clean(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<MaintenanceRecordModel> createMaintenance(
    int vehicleId,
    MaintenanceRecordRequestModel request,
  ) async {
    try {
      final response = await _apiService.createMaintenance(vehicleId, request);
      if (response.data == null) {
        throw Exception(response.message ?? 'Failed to create maintenance record');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<MaintenanceRecordPageModel> listMaintenance(
    int vehicleId, {
    String? maintenanceType,
    String? fromDate,
    String? toDate,
    int page = 0,
    int size = 10,
    String sortBy = 'serviceDate',
    String sortDir = 'desc',
  }) async {
    try {
      final response = await _apiService.listMaintenance(
        vehicleId,
        maintenanceType: _clean(maintenanceType),
        fromDate: _clean(fromDate),
        toDate: _clean(toDate),
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      if (response.data == null) {
        throw Exception(response.message ?? 'Maintenance list response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<MaintenanceRecordModel> getMaintenance(
      int vehicleId, int maintenanceId) async {
    try {
      final response =
          await _apiService.getMaintenance(vehicleId, maintenanceId);
      if (response.data == null) {
        throw Exception(response.message ?? 'Maintenance record not found');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<MaintenanceRecordModel> updateMaintenance(
    int vehicleId,
    int maintenanceId,
    MaintenanceRecordRequestModel request,
  ) async {
    try {
      final response = await _apiService.updateMaintenance(
          vehicleId, maintenanceId, request);
      if (response.data == null) {
        throw Exception(response.message ?? 'Failed to update maintenance record');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<void> deleteMaintenance(int vehicleId, int maintenanceId) async {
    try {
      await _apiService.deleteMaintenance(vehicleId, maintenanceId);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  @override
  Future<MaintenanceHistoryModel> getMaintenanceHistory(
    int vehicleId, {
    String? maintenanceType,
    String? fromDate,
    String? toDate,
    int page = 0,
    int size = 10,
    String sortBy = 'serviceDate',
    String sortDir = 'desc',
  }) async {
    try {
      final response = await _apiService.getMaintenanceHistory(
        vehicleId,
        maintenanceType: _clean(maintenanceType),
        fromDate: _clean(fromDate),
        toDate: _clean(toDate),
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      if (response.data == null) {
        throw Exception(
            response.message ?? 'Maintenance history response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
