import 'package:json_annotation/json_annotation.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/entities/maintenance_record_entity.dart';

part 'maintenance_models.g.dart';

@JsonSerializable()
class MaintenanceRecordModel {
  final int id;
  final int vehicleId;
  final String? vehicleNumber;
  final String serviceDate;
  final String maintenanceType;
  final double cost;
  final String? workshop;
  final String? description;
  final String? createdAt;
  final String? updatedAt;

  const MaintenanceRecordModel({
    required this.id,
    required this.vehicleId,
    this.vehicleNumber,
    required this.serviceDate,
    required this.maintenanceType,
    required this.cost,
    this.workshop,
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  factory MaintenanceRecordModel.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceRecordModelFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceRecordModelToJson(this);

  MaintenanceRecordEntity toEntity() {
    return MaintenanceRecordEntity(
      id: id,
      vehicleId: vehicleId,
      vehicleNumber: vehicleNumber,
      serviceDate: serviceDate,
      maintenanceType: maintenanceType,
      cost: cost,
      workshop: workshop,
      description: description,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

@JsonSerializable()
class MaintenanceRecordPageModel {
  final List<MaintenanceRecordModel> content;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool last;
  final bool hasNext;

  const MaintenanceRecordPageModel({
    required this.content,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.last,
    this.hasNext = false,
  });

  factory MaintenanceRecordPageModel.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceRecordPageModelFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceRecordPageModelToJson(this);

  MaintenanceRecordPageEntity toEntity() {
    return MaintenanceRecordPageEntity(
      content: content.map((m) => m.toEntity()).toList(),
      pageNumber: pageNumber,
      pageSize: pageSize,
      totalElements: totalElements,
      totalPages: totalPages,
      isLast: last,
      hasNext: hasNext,
    );
  }
}

@JsonSerializable()
class MaintenanceHistoryModel {
  final int vehicleId;
  final String? vehicleNumber;
  final MaintenanceRecordPageModel records;
  final int totalRecords;
  final double totalCost;
  final double averageCost;
  final String? earliestServiceDate;
  final String? latestServiceDate;
  final Map<String, dynamic>? costByType;

  const MaintenanceHistoryModel({
    required this.vehicleId,
    this.vehicleNumber,
    required this.records,
    this.totalRecords = 0,
    this.totalCost = 0,
    this.averageCost = 0,
    this.earliestServiceDate,
    this.latestServiceDate,
    this.costByType,
  });

  factory MaintenanceHistoryModel.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceHistoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceHistoryModelToJson(this);

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  MaintenanceHistoryEntity toEntity() {
    return MaintenanceHistoryEntity(
      vehicleId: vehicleId,
      vehicleNumber: vehicleNumber,
      records: records.toEntity(),
      totalRecords: totalRecords,
      totalCost: totalCost,
      averageCost: averageCost,
      earliestServiceDate: earliestServiceDate,
      latestServiceDate: latestServiceDate,
      costByType: (costByType ?? const {})
          .map((key, value) => MapEntry(key, _toDouble(value))),
    );
  }
}

@JsonSerializable()
class MaintenanceRecordSingleApiResponse {
  final bool success;
  final String? message;
  final MaintenanceRecordModel? data;
  final String? timestamp;

  const MaintenanceRecordSingleApiResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory MaintenanceRecordSingleApiResponse.fromJson(
          Map<String, dynamic> json) =>
      _$MaintenanceRecordSingleApiResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$MaintenanceRecordSingleApiResponseToJson(this);
}

@JsonSerializable()
class MaintenanceRecordPageApiResponse {
  final bool success;
  final String? message;
  final MaintenanceRecordPageModel? data;
  final String? timestamp;

  const MaintenanceRecordPageApiResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory MaintenanceRecordPageApiResponse.fromJson(
          Map<String, dynamic> json) =>
      _$MaintenanceRecordPageApiResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$MaintenanceRecordPageApiResponseToJson(this);
}

@JsonSerializable()
class MaintenanceHistoryApiResponse {
  final bool success;
  final String? message;
  final MaintenanceHistoryModel? data;
  final String? timestamp;

  const MaintenanceHistoryApiResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory MaintenanceHistoryApiResponse.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceHistoryApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceHistoryApiResponseToJson(this);
}

@JsonSerializable()
class MaintenanceActionResponse {
  final bool success;
  final String? message;
  final String? timestamp;

  const MaintenanceActionResponse({
    required this.success,
    this.message,
    this.timestamp,
  });

  factory MaintenanceActionResponse.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceActionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceActionResponseToJson(this);
}

@JsonSerializable()
class MaintenanceRecordRequestModel {
  final String serviceDate;
  final String maintenanceType;
  final double cost;
  final String? workshop;
  final String? description;

  const MaintenanceRecordRequestModel({
    required this.serviceDate,
    required this.maintenanceType,
    required this.cost,
    this.workshop,
    this.description,
  });

  factory MaintenanceRecordRequestModel.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceRecordRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceRecordRequestModelToJson(this);
}
