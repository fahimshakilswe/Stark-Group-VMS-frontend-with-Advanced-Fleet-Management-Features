import 'package:stark_vms_frontend/core/error/exceptions.dart';
import 'package:stark_vms_frontend/core/error/failures.dart';
import 'package:stark_vms_frontend/features/maintenance/data/datasources/maintenance_remote_datasource.dart';
import 'package:stark_vms_frontend/features/maintenance/data/models/maintenance_models.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/entities/maintenance_record_entity.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/repositories/maintenance_repository.dart';

class MaintenanceRepositoryImpl implements MaintenanceRepository {
  final MaintenanceRemoteDataSource _remoteDataSource;

  MaintenanceRepositoryImpl(this._remoteDataSource);

  @override
  Future<MaintenanceRecordEntity> createMaintenance({
    required int vehicleId,
    required String serviceDate,
    required String maintenanceType,
    required double cost,
    String? workshop,
    String? description,
  }) async {
    try {
      final model = await _remoteDataSource.createMaintenance(
        vehicleId,
        MaintenanceRecordRequestModel(
          serviceDate: serviceDate,
          maintenanceType: maintenanceType,
          cost: cost,
          workshop: workshop,
          description: description,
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
  Future<MaintenanceRecordPageEntity> listMaintenance(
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
      final model = await _remoteDataSource.listMaintenance(
        vehicleId,
        maintenanceType: maintenanceType,
        fromDate: fromDate,
        toDate: toDate,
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
  Future<MaintenanceRecordEntity> getMaintenance(
      int vehicleId, int maintenanceId) async {
    try {
      final model =
          await _remoteDataSource.getMaintenance(vehicleId, maintenanceId);
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<MaintenanceRecordEntity> updateMaintenance({
    required int vehicleId,
    required int maintenanceId,
    required String serviceDate,
    required String maintenanceType,
    required double cost,
    String? workshop,
    String? description,
  }) async {
    try {
      final model = await _remoteDataSource.updateMaintenance(
        vehicleId,
        maintenanceId,
        MaintenanceRecordRequestModel(
          serviceDate: serviceDate,
          maintenanceType: maintenanceType,
          cost: cost,
          workshop: workshop,
          description: description,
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
  Future<void> deleteMaintenance(int vehicleId, int maintenanceId) async {
    try {
      await _remoteDataSource.deleteMaintenance(vehicleId, maintenanceId);
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<MaintenanceHistoryEntity> getMaintenanceHistory(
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
      final model = await _remoteDataSource.getMaintenanceHistory(
        vehicleId,
        maintenanceType: maintenanceType,
        fromDate: fromDate,
        toDate: toDate,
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
