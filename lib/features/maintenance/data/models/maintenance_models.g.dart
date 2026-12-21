// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'maintenance_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MaintenanceRecordModel _$MaintenanceRecordModelFromJson(
  Map<String, dynamic> json,
) => MaintenanceRecordModel(
  id: (json['id'] as num).toInt(),
  vehicleId: (json['vehicleId'] as num).toInt(),
  vehicleNumber: json['vehicleNumber'] as String?,
  serviceDate: json['serviceDate'] as String,
  maintenanceType: json['maintenanceType'] as String,
  cost: (json['cost'] as num).toDouble(),
  workshop: json['workshop'] as String?,
  description: json['description'] as String?,
  createdAt: json['createdAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
);

Map<String, dynamic> _$MaintenanceRecordModelToJson(
  MaintenanceRecordModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'vehicleId': instance.vehicleId,
  'vehicleNumber': instance.vehicleNumber,
  'serviceDate': instance.serviceDate,
  'maintenanceType': instance.maintenanceType,
  'cost': instance.cost,
  'workshop': instance.workshop,
  'description': instance.description,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};

MaintenanceRecordPageModel _$MaintenanceRecordPageModelFromJson(
  Map<String, dynamic> json,
) => MaintenanceRecordPageModel(
  content: (json['content'] as List<dynamic>)
      .map((e) => MaintenanceRecordModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pageNumber: (json['pageNumber'] as num).toInt(),
  pageSize: (json['pageSize'] as num).toInt(),
  totalElements: (json['totalElements'] as num).toInt(),
  totalPages: (json['totalPages'] as num).toInt(),
  last: json['last'] as bool,
  hasNext: json['hasNext'] as bool? ?? false,
);

Map<String, dynamic> _$MaintenanceRecordPageModelToJson(
  MaintenanceRecordPageModel instance,
) => <String, dynamic>{
  'content': instance.content,
  'pageNumber': instance.pageNumber,
  'pageSize': instance.pageSize,
  'totalElements': instance.totalElements,
  'totalPages': instance.totalPages,
  'last': instance.last,
  'hasNext': instance.hasNext,
};

MaintenanceHistoryModel _$MaintenanceHistoryModelFromJson(
  Map<String, dynamic> json,
) => MaintenanceHistoryModel(
  vehicleId: (json['vehicleId'] as num).toInt(),
  vehicleNumber: json['vehicleNumber'] as String?,
  records: MaintenanceRecordPageModel.fromJson(
    json['records'] as Map<String, dynamic>,
  ),
  totalRecords: (json['totalRecords'] as num?)?.toInt() ?? 0,
  totalCost: (json['totalCost'] as num?)?.toDouble() ?? 0,
  averageCost: (json['averageCost'] as num?)?.toDouble() ?? 0,
  earliestServiceDate: json['earliestServiceDate'] as String?,
  latestServiceDate: json['latestServiceDate'] as String?,
  costByType: json['costByType'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$MaintenanceHistoryModelToJson(
  MaintenanceHistoryModel instance,
) => <String, dynamic>{
  'vehicleId': instance.vehicleId,
  'vehicleNumber': instance.vehicleNumber,
  'records': instance.records,
  'totalRecords': instance.totalRecords,
  'totalCost': instance.totalCost,
  'averageCost': instance.averageCost,
  'earliestServiceDate': instance.earliestServiceDate,
  'latestServiceDate': instance.latestServiceDate,
  'costByType': instance.costByType,
};

MaintenanceRecordSingleApiResponse _$MaintenanceRecordSingleApiResponseFromJson(
  Map<String, dynamic> json,
) => MaintenanceRecordSingleApiResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : MaintenanceRecordModel.fromJson(json['data'] as Map<String, dynamic>),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$MaintenanceRecordSingleApiResponseToJson(
  MaintenanceRecordSingleApiResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

MaintenanceRecordPageApiResponse _$MaintenanceRecordPageApiResponseFromJson(
  Map<String, dynamic> json,
) => MaintenanceRecordPageApiResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : MaintenanceRecordPageModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$MaintenanceRecordPageApiResponseToJson(
  MaintenanceRecordPageApiResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

MaintenanceHistoryApiResponse _$MaintenanceHistoryApiResponseFromJson(
  Map<String, dynamic> json,
) => MaintenanceHistoryApiResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : MaintenanceHistoryModel.fromJson(json['data'] as Map<String, dynamic>),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$MaintenanceHistoryApiResponseToJson(
  MaintenanceHistoryApiResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

MaintenanceActionResponse _$MaintenanceActionResponseFromJson(
  Map<String, dynamic> json,
) => MaintenanceActionResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$MaintenanceActionResponseToJson(
  MaintenanceActionResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'timestamp': instance.timestamp,
};

MaintenanceRecordRequestModel _$MaintenanceRecordRequestModelFromJson(
  Map<String, dynamic> json,
) => MaintenanceRecordRequestModel(
  serviceDate: json['serviceDate'] as String,
  maintenanceType: json['maintenanceType'] as String,
  cost: (json['cost'] as num).toDouble(),
  workshop: json['workshop'] as String?,
  description: json['description'] as String?,
);

Map<String, dynamic> _$MaintenanceRecordRequestModelToJson(
  MaintenanceRecordRequestModel instance,
) => <String, dynamic>{
  'serviceDate': instance.serviceDate,
  'maintenanceType': instance.maintenanceType,
  'cost': instance.cost,
  'workshop': instance.workshop,
  'description': instance.description,
};
