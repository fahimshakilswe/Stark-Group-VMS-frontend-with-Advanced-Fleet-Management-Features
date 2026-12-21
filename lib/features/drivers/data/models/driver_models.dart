import 'package:json_annotation/json_annotation.dart';
import 'package:stark_vms_frontend/features/drivers/domain/entities/driver_entity.dart';
import 'package:stark_vms_frontend/features/vehicles/data/models/vehicle_model.dart';

part 'driver_models.g.dart';

@JsonSerializable()
class DriverModel {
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

  const DriverModel({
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

  factory DriverModel.fromJson(Map<String, dynamic> json) =>
      _$DriverModelFromJson(json);

  Map<String, dynamic> toJson() => _$DriverModelToJson(this);

  DriverEntity toEntity() {
    return DriverEntity(
      id: id,
      fullName: fullName,
      phoneNumber: phoneNumber,
      email: email,
      licenceNumber: licenceNumber,
      licenceExpiryDate: licenceExpiryDate,
      licenceExpired: licenceExpired,
      address: address,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

@JsonSerializable()
class DriverPageModel {
  final List<DriverModel> content;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool last;

  const DriverPageModel({
    required this.content,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.last,
  });

  factory DriverPageModel.fromJson(Map<String, dynamic> json) =>
      _$DriverPageModelFromJson(json);

  Map<String, dynamic> toJson() => _$DriverPageModelToJson(this);

  DriverPageEntity toEntity() {
    return DriverPageEntity(
      content: content.map((m) => m.toEntity()).toList(),
      pageNumber: pageNumber,
      pageSize: pageSize,
      totalElements: totalElements,
      totalPages: totalPages,
      isLast: last,
    );
  }
}

@JsonSerializable()
class DriverSingleApiResponse {
  final bool success;
  final String? message;
  final DriverModel? data;
  final String? timestamp;

  const DriverSingleApiResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory DriverSingleApiResponse.fromJson(Map<String, dynamic> json) =>
      _$DriverSingleApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DriverSingleApiResponseToJson(this);
}

@JsonSerializable()
class DriverPageApiResponse {
  final bool success;
  final String? message;
  final DriverPageModel? data;
  final String? timestamp;

  const DriverPageApiResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory DriverPageApiResponse.fromJson(Map<String, dynamic> json) =>
      _$DriverPageApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DriverPageApiResponseToJson(this);
}

@JsonSerializable()
class DriverActionResponse {
  final bool success;
  final String? message;
  final String? timestamp;

  const DriverActionResponse({
    required this.success,
    this.message,
    this.timestamp,
  });

  factory DriverActionResponse.fromJson(Map<String, dynamic> json) =>
      _$DriverActionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DriverActionResponseToJson(this);
}

@JsonSerializable()
class DriverVehiclesApiResponse {
  final bool success;
  final String? message;
  final List<VehicleModel>? data;
  final String? timestamp;

  const DriverVehiclesApiResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory DriverVehiclesApiResponse.fromJson(Map<String, dynamic> json) =>
      _$DriverVehiclesApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DriverVehiclesApiResponseToJson(this);
}

@JsonSerializable()
class DriverRequestModel {
  final String fullName;
  final String phoneNumber;
  final String email;
  final String licenceNumber;
  final String licenceExpiryDate;
  final String? address;
  final String status;

  const DriverRequestModel({
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.licenceNumber,
    required this.licenceExpiryDate,
    this.address,
    required this.status,
  });

  factory DriverRequestModel.fromJson(Map<String, dynamic> json) =>
      _$DriverRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$DriverRequestModelToJson(this);
}

@JsonSerializable()
class DriverAssignmentModel {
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

  const DriverAssignmentModel({
    required this.id,
    required this.driverId,
    this.driverName,
    this.driverPhone,
    this.licenceNumber,
    required this.vehicleId,
    this.vehicleNumber,
    this.startDate,
    this.endDate,
    this.active = false,
    this.createdAt,
    this.updatedAt,
  });

  factory DriverAssignmentModel.fromJson(Map<String, dynamic> json) =>
      _$DriverAssignmentModelFromJson(json);

  Map<String, dynamic> toJson() => _$DriverAssignmentModelToJson(this);

  DriverAssignmentEntity toEntity() {
    return DriverAssignmentEntity(
      id: id,
      driverId: driverId,
      driverName: driverName,
      driverPhone: driverPhone,
      licenceNumber: licenceNumber,
      vehicleId: vehicleId,
      vehicleNumber: vehicleNumber,
      startDate: startDate,
      endDate: endDate,
      active: active,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

@JsonSerializable()
class DriverAssignmentSingleApiResponse {
  final bool success;
  final String? message;
  final DriverAssignmentModel? data;
  final String? timestamp;

  const DriverAssignmentSingleApiResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory DriverAssignmentSingleApiResponse.fromJson(
          Map<String, dynamic> json) =>
      _$DriverAssignmentSingleApiResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$DriverAssignmentSingleApiResponseToJson(this);
}

@JsonSerializable()
class DriverAssignmentListApiResponse {
  final bool success;
  final String? message;
  final List<DriverAssignmentModel>? data;
  final String? timestamp;

  const DriverAssignmentListApiResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory DriverAssignmentListApiResponse.fromJson(
          Map<String, dynamic> json) =>
      _$DriverAssignmentListApiResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$DriverAssignmentListApiResponseToJson(this);
}

@JsonSerializable()
class DriverAssignmentRequestModel {
  final int driverId;
  final String? startDate;

  const DriverAssignmentRequestModel({
    required this.driverId,
    this.startDate,
  });

  factory DriverAssignmentRequestModel.fromJson(Map<String, dynamic> json) =>
      _$DriverAssignmentRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$DriverAssignmentRequestModelToJson(this);
}
