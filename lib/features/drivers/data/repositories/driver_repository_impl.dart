import 'package:stark_vms_frontend/core/error/exceptions.dart';
import 'package:stark_vms_frontend/core/error/failures.dart';
import 'package:stark_vms_frontend/features/drivers/data/datasources/driver_remote_datasource.dart';
import 'package:stark_vms_frontend/features/drivers/data/models/driver_models.dart';
import 'package:stark_vms_frontend/features/drivers/domain/entities/driver_entity.dart';
import 'package:stark_vms_frontend/features/drivers/domain/repositories/driver_repository.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/entities/vehicle_entity.dart';

class DriverRepositoryImpl implements DriverRepository {
  final DriverRemoteDataSource _remoteDataSource;

  DriverRepositoryImpl(this._remoteDataSource);

  @override
  Future<DriverEntity> createDriver({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String licenceNumber,
    required String licenceExpiryDate,
    String? address,
    required String status,
  }) async {
    try {
      final model = await _remoteDataSource.createDriver(
        DriverRequestModel(
          fullName: fullName,
          phoneNumber: phoneNumber,
          email: email,
          licenceNumber: licenceNumber,
          licenceExpiryDate: licenceExpiryDate,
          address: address,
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
  Future<DriverPageEntity> getDrivers({
    String? search,
    String? status,
    int page = 0,
    int size = 10,
    String sortBy = 'createdAt',
    String sortDir = 'desc',
  }) async {
    try {
      final model = await _remoteDataSource.getDrivers(
        search: search,
        status: status,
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
  Future<DriverEntity> getDriver(int id) async {
    try {
      final model = await _remoteDataSource.getDriver(id);
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<DriverEntity> updateDriver({
    required int id,
    required String fullName,
    required String phoneNumber,
    required String email,
    required String licenceNumber,
    required String licenceExpiryDate,
    String? address,
    required String status,
  }) async {
    try {
      final model = await _remoteDataSource.updateDriver(
        id,
        DriverRequestModel(
          fullName: fullName,
          phoneNumber: phoneNumber,
          email: email,
          licenceNumber: licenceNumber,
          licenceExpiryDate: licenceExpiryDate,
          address: address,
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
  Future<void> deleteDriver(int id) async {
    try {
      await _remoteDataSource.deleteDriver(id);
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<List<VehicleEntity>> getDriverVehicles(int driverId) async {
    try {
      final models = await _remoteDataSource.getDriverVehicles(driverId);
      return models.map((m) => m.toEntity()).toList();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<DriverAssignmentEntity> assignDriver({
    required int vehicleId,
    required int driverId,
    String? startDate,
  }) async {
    try {
      final model = await _remoteDataSource.assignDriver(
        vehicleId,
        DriverAssignmentRequestModel(driverId: driverId, startDate: startDate),
      );
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<DriverAssignmentEntity> changeDriver({
    required int vehicleId,
    required int driverId,
    String? startDate,
  }) async {
    try {
      final model = await _remoteDataSource.changeDriver(
        vehicleId,
        DriverAssignmentRequestModel(driverId: driverId, startDate: startDate),
      );
      return model.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<void> removeDriver(int vehicleId) async {
    try {
      await _remoteDataSource.removeDriver(vehicleId);
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<DriverAssignmentEntity?> getCurrentAssignment(int vehicleId) async {
    try {
      final model = await _remoteDataSource.getCurrentAssignment(vehicleId);
      return model?.toEntity();
    } on AppException catch (e) {
      throw _map(e);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<List<DriverAssignmentEntity>> getAssignmentHistory(
      int vehicleId) async {
    try {
      final models = await _remoteDataSource.getAssignmentHistory(vehicleId);
      return models.map((m) => m.toEntity()).toList();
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
