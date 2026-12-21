import 'package:stark_vms_frontend/features/vehicles/domain/entities/vehicle_entity.dart';

/// Domain entity for a driver (`DriverResponse`).
class DriverEntity {
  final int id;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String licenceNumber;
  final String licenceExpiryDate;
  final bool licenceExpired;
  final String? address;
  final String status;
  final String? createdAt;
  final String? updatedAt;

  const DriverEntity({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.licenceNumber,
    required this.licenceExpiryDate,
    this.licenceExpired = false,
    this.address,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DriverEntity && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class DriverPageEntity {
  final List<DriverEntity> content;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool isLast;

  const DriverPageEntity({
    required this.content,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.isLast,
  });

  static const empty = DriverPageEntity(
    content: [],
    pageNumber: 0,
    pageSize: 10,
    totalElements: 0,
    totalPages: 0,
    isLast: true,
  );
}

/// Domain entity for a driver-vehicle assignment (`DriverAssignmentResponse`).
class DriverAssignmentEntity {
  final int id;
  final int driverId;
  final String? driverName;
  final String? driverPhone;
  final String? licenceNumber;
  final int vehicleId;
  final String? vehicleNumber;
  final String? startDate;
  final String? endDate;
  final bool active;
  final String? createdAt;
  final String? updatedAt;

  const DriverAssignmentEntity({
    required this.id,
    required this.driverId,
    this.driverName,
    this.driverPhone,
    this.licenceNumber,
    required this.vehicleId,
    this.vehicleNumber,
    this.startDate,
    this.endDate,
    required this.active,
    this.createdAt,
    this.updatedAt,
  });
}

class DriverVehiclesResult {
  final List<VehicleEntity> vehicles;

  const DriverVehiclesResult({required this.vehicles});
}
