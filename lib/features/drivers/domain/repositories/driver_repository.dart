import 'package:stark_vms_frontend/features/drivers/domain/entities/driver_entity.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/entities/vehicle_entity.dart';

abstract class DriverRepository {
  Future<DriverEntity> createDriver({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String licenceNumber,
    required String licenceExpiryDate,
    String? address,
    required String status,
  });

  Future<DriverPageEntity> getDrivers({
    String? search,
    String? status,
    int page = 0,
    int size = 10,
    String sortBy = 'createdAt',
    String sortDir = 'desc',
  });

  Future<DriverEntity> getDriver(int id);

  Future<DriverEntity> updateDriver({
    required int id,
    required String fullName,
    required String phoneNumber,
    required String email,
    required String licenceNumber,
    required String licenceExpiryDate,
    String? address,
    required String status,
  });

  Future<void> deleteDriver(int id);

  Future<List<VehicleEntity>> getDriverVehicles(int driverId);

  Future<DriverAssignmentEntity> assignDriver({
    required int vehicleId,
    required int driverId,
    String? startDate,
  });

  Future<DriverAssignmentEntity> changeDriver({
    required int vehicleId,
    required int driverId,
    String? startDate,
  });

  Future<void> removeDriver(int vehicleId);

  Future<DriverAssignmentEntity?> getCurrentAssignment(int vehicleId);

  Future<List<DriverAssignmentEntity>> getAssignmentHistory(int vehicleId);
}
