// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DriverModel _$DriverModelFromJson(Map<String, dynamic> json) => DriverModel(
  id: (json['id'] as num).toInt(),
  fullName: json['fullName'] as String,
  phoneNumber: json['phoneNumber'] as String,
  email: json['email'] as String,
  licenceNumber: json['licenceNumber'] as String,
  licenceExpiryDate: json['licenceExpiryDate'] as String,
  licenceExpired: json['licenceExpired'] as bool? ?? false,
  address: json['address'] as String?,
  status: json['status'] as String,
  createdAt: json['createdAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
);

Map<String, dynamic> _$DriverModelToJson(DriverModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'phoneNumber': instance.phoneNumber,
      'email': instance.email,
      'licenceNumber': instance.licenceNumber,
      'licenceExpiryDate': instance.licenceExpiryDate,
      'licenceExpired': instance.licenceExpired,
      'address': instance.address,
      'status': instance.status,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };

DriverPageModel _$DriverPageModelFromJson(Map<String, dynamic> json) =>
    DriverPageModel(
      content: (json['content'] as List<dynamic>)
          .map((e) => DriverModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pageNumber: (json['pageNumber'] as num).toInt(),
      pageSize: (json['pageSize'] as num).toInt(),
      totalElements: (json['totalElements'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      last: json['last'] as bool,
    );

Map<String, dynamic> _$DriverPageModelToJson(DriverPageModel instance) =>
    <String, dynamic>{
      'content': instance.content,
      'pageNumber': instance.pageNumber,
      'pageSize': instance.pageSize,
      'totalElements': instance.totalElements,
      'totalPages': instance.totalPages,
      'last': instance.last,
    };

DriverSingleApiResponse _$DriverSingleApiResponseFromJson(
  Map<String, dynamic> json,
) => DriverSingleApiResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : DriverModel.fromJson(json['data'] as Map<String, dynamic>),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$DriverSingleApiResponseToJson(
  DriverSingleApiResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

DriverPageApiResponse _$DriverPageApiResponseFromJson(
  Map<String, dynamic> json,
) => DriverPageApiResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : DriverPageModel.fromJson(json['data'] as Map<String, dynamic>),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$DriverPageApiResponseToJson(
  DriverPageApiResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

DriverActionResponse _$DriverActionResponseFromJson(
  Map<String, dynamic> json,
) => DriverActionResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$DriverActionResponseToJson(
  DriverActionResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'timestamp': instance.timestamp,
};

DriverVehiclesApiResponse _$DriverVehiclesApiResponseFromJson(
  Map<String, dynamic> json,
) => DriverVehiclesApiResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => VehicleModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$DriverVehiclesApiResponseToJson(
  DriverVehiclesApiResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

DriverRequestModel _$DriverRequestModelFromJson(Map<String, dynamic> json) =>
    DriverRequestModel(
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      email: json['email'] as String,
      licenceNumber: json['licenceNumber'] as String,
      licenceExpiryDate: json['licenceExpiryDate'] as String,
      address: json['address'] as String?,
      status: json['status'] as String,
    );

Map<String, dynamic> _$DriverRequestModelToJson(DriverRequestModel instance) =>
    <String, dynamic>{
      'fullName': instance.fullName,
      'phoneNumber': instance.phoneNumber,
      'email': instance.email,
      'licenceNumber': instance.licenceNumber,
      'licenceExpiryDate': instance.licenceExpiryDate,
      'address': instance.address,
      'status': instance.status,
    };

DriverAssignmentModel _$DriverAssignmentModelFromJson(
  Map<String, dynamic> json,
) => DriverAssignmentModel(
  id: (json['id'] as num).toInt(),
  driverId: (json['driverId'] as num).toInt(),
  driverName: json['driverName'] as String?,
  driverPhone: json['driverPhone'] as String?,
  licenceNumber: json['licenceNumber'] as String?,
  vehicleId: (json['vehicleId'] as num).toInt(),
  vehicleNumber: json['vehicleNumber'] as String?,
  startDate: json['startDate'] as String?,
  endDate: json['endDate'] as String?,
  active: json['active'] as bool? ?? false,
  createdAt: json['createdAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
);

Map<String, dynamic> _$DriverAssignmentModelToJson(
  DriverAssignmentModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'driverId': instance.driverId,
  'driverName': instance.driverName,
  'driverPhone': instance.driverPhone,
  'licenceNumber': instance.licenceNumber,
  'vehicleId': instance.vehicleId,
  'vehicleNumber': instance.vehicleNumber,
  'startDate': instance.startDate,
  'endDate': instance.endDate,
  'active': instance.active,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};

DriverAssignmentSingleApiResponse _$DriverAssignmentSingleApiResponseFromJson(
  Map<String, dynamic> json,
) => DriverAssignmentSingleApiResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : DriverAssignmentModel.fromJson(json['data'] as Map<String, dynamic>),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$DriverAssignmentSingleApiResponseToJson(
  DriverAssignmentSingleApiResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

DriverAssignmentListApiResponse _$DriverAssignmentListApiResponseFromJson(
  Map<String, dynamic> json,
) => DriverAssignmentListApiResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => DriverAssignmentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$DriverAssignmentListApiResponseToJson(
  DriverAssignmentListApiResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

DriverAssignmentRequestModel _$DriverAssignmentRequestModelFromJson(
  Map<String, dynamic> json,
) => DriverAssignmentRequestModel(
  driverId: (json['driverId'] as num).toInt(),
  startDate: json['startDate'] as String?,
);

Map<String, dynamic> _$DriverAssignmentRequestModelToJson(
  DriverAssignmentRequestModel instance,
) => <String, dynamic>{
  'driverId': instance.driverId,
  'startDate': instance.startDate,
};
