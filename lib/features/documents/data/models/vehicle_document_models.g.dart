// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_document_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VehicleDocumentModel _$VehicleDocumentModelFromJson(
  Map<String, dynamic> json,
) => VehicleDocumentModel(
  id: (json['id'] as num).toInt(),
  vehicleId: (json['vehicleId'] as num).toInt(),
  vehicleNumber: json['vehicleNumber'] as String?,
  documentType: json['documentType'] as String,
  originalFilename: json['originalFilename'] as String,
  storageReference: json['storageReference'] as String? ?? '',
  contentType: json['contentType'] as String? ?? '',
  fileSize: (json['fileSize'] as num?)?.toInt(),
  issueDate: json['issueDate'] as String?,
  expiryDate: json['expiryDate'] as String?,
  expiryStatus: json['expiryStatus'] as String? ?? 'NO_EXPIRY_DATE',
  daysUntilExpiry: (json['daysUntilExpiry'] as num?)?.toInt(),
  expiryWarningDays: (json['expiryWarningDays'] as num?)?.toInt() ?? 30,
  status: json['status'] as String? ?? 'ACTIVE',
  uploadedBy: json['uploadedBy'] as String?,
  uploadedAt: json['uploadedAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
);

Map<String, dynamic> _$VehicleDocumentModelToJson(
  VehicleDocumentModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'vehicleId': instance.vehicleId,
  'vehicleNumber': instance.vehicleNumber,
  'documentType': instance.documentType,
  'originalFilename': instance.originalFilename,
  'storageReference': instance.storageReference,
  'contentType': instance.contentType,
  'fileSize': instance.fileSize,
  'issueDate': instance.issueDate,
  'expiryDate': instance.expiryDate,
  'expiryStatus': instance.expiryStatus,
  'daysUntilExpiry': instance.daysUntilExpiry,
  'expiryWarningDays': instance.expiryWarningDays,
  'status': instance.status,
  'uploadedBy': instance.uploadedBy,
  'uploadedAt': instance.uploadedAt,
  'updatedAt': instance.updatedAt,
};

VehicleDocumentPageModel _$VehicleDocumentPageModelFromJson(
  Map<String, dynamic> json,
) => VehicleDocumentPageModel(
  content: (json['content'] as List<dynamic>)
      .map((e) => VehicleDocumentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pageNumber: (json['pageNumber'] as num).toInt(),
  pageSize: (json['pageSize'] as num).toInt(),
  totalElements: (json['totalElements'] as num).toInt(),
  totalPages: (json['totalPages'] as num).toInt(),
  last: json['last'] as bool,
  hasNext: json['hasNext'] as bool? ?? false,
);

Map<String, dynamic> _$VehicleDocumentPageModelToJson(
  VehicleDocumentPageModel instance,
) => <String, dynamic>{
  'content': instance.content,
  'pageNumber': instance.pageNumber,
  'pageSize': instance.pageSize,
  'totalElements': instance.totalElements,
  'totalPages': instance.totalPages,
  'last': instance.last,
  'hasNext': instance.hasNext,
};

VehicleDocumentSingleApiResponse _$VehicleDocumentSingleApiResponseFromJson(
  Map<String, dynamic> json,
) => VehicleDocumentSingleApiResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : VehicleDocumentModel.fromJson(json['data'] as Map<String, dynamic>),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$VehicleDocumentSingleApiResponseToJson(
  VehicleDocumentSingleApiResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

VehicleDocumentPageApiResponse _$VehicleDocumentPageApiResponseFromJson(
  Map<String, dynamic> json,
) => VehicleDocumentPageApiResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : VehicleDocumentPageModel.fromJson(json['data'] as Map<String, dynamic>),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$VehicleDocumentPageApiResponseToJson(
  VehicleDocumentPageApiResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

DocumentExpirySummaryModel _$DocumentExpirySummaryModelFromJson(
  Map<String, dynamic> json,
) => DocumentExpirySummaryModel(
  totalDocuments: (json['totalDocuments'] as num?)?.toInt() ?? 0,
  noExpiryDate: (json['noExpiryDate'] as num?)?.toInt() ?? 0,
  expired: (json['expired'] as num?)?.toInt() ?? 0,
  expiringSoon: (json['expiringSoon'] as num?)?.toInt() ?? 0,
  valid: (json['valid'] as num?)?.toInt() ?? 0,
  warningDays: (json['warningDays'] as num?)?.toInt() ?? 30,
  expiringSoonDocuments: (json['expiringSoonDocuments'] as List<dynamic>?)
      ?.map((e) => VehicleDocumentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$DocumentExpirySummaryModelToJson(
  DocumentExpirySummaryModel instance,
) => <String, dynamic>{
  'totalDocuments': instance.totalDocuments,
  'noExpiryDate': instance.noExpiryDate,
  'expired': instance.expired,
  'expiringSoon': instance.expiringSoon,
  'valid': instance.valid,
  'warningDays': instance.warningDays,
  'expiringSoonDocuments': instance.expiringSoonDocuments,
};

DocumentExpirySummaryApiResponse _$DocumentExpirySummaryApiResponseFromJson(
  Map<String, dynamic> json,
) => DocumentExpirySummaryApiResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : DocumentExpirySummaryModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$DocumentExpirySummaryApiResponseToJson(
  DocumentExpirySummaryApiResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

VehicleDocumentActionResponse _$VehicleDocumentActionResponseFromJson(
  Map<String, dynamic> json,
) => VehicleDocumentActionResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$VehicleDocumentActionResponseToJson(
  VehicleDocumentActionResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'timestamp': instance.timestamp,
};

VehicleDocumentUpdateRequestModel _$VehicleDocumentUpdateRequestModelFromJson(
  Map<String, dynamic> json,
) => VehicleDocumentUpdateRequestModel(
  documentType: json['documentType'] as String?,
  originalFilename: json['originalFilename'] as String?,
  issueDate: json['issueDate'] as String?,
  expiryDate: json['expiryDate'] as String?,
  status: json['status'] as String?,
);

Map<String, dynamic> _$VehicleDocumentUpdateRequestModelToJson(
  VehicleDocumentUpdateRequestModel instance,
) => <String, dynamic>{
  'documentType': instance.documentType,
  'originalFilename': instance.originalFilename,
  'issueDate': instance.issueDate,
  'expiryDate': instance.expiryDate,
  'status': instance.status,
};
