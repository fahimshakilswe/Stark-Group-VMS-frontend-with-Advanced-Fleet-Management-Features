import 'package:json_annotation/json_annotation.dart';
import 'package:stark_vms_frontend/features/documents/domain/entities/vehicle_document_entity.dart';

part 'vehicle_document_models.g.dart';

@JsonSerializable()
class VehicleDocumentModel {
  final int id;
  final int vehicleId;
  final String? vehicleNumber;
  final String documentType;
  final String originalFilename;
  final String storageReference;
  final String contentType;
  final int? fileSize;
  final String? issueDate;
  final String? expiryDate;
  final String expiryStatus;
  final int? daysUntilExpiry;
  final int expiryWarningDays;
  final String status;
  final String? uploadedBy;
  final String? uploadedAt;
  final String? updatedAt;

  const VehicleDocumentModel({
    required this.id,
    required this.vehicleId,
    this.vehicleNumber,
    required this.documentType,
    required this.originalFilename,
    this.storageReference = '',
    this.contentType = '',
    this.fileSize,
    this.issueDate,
    this.expiryDate,
    this.expiryStatus = 'NO_EXPIRY_DATE',
    this.daysUntilExpiry,
    this.expiryWarningDays = 30,
    this.status = 'ACTIVE',
    this.uploadedBy,
    this.uploadedAt,
    this.updatedAt,
  });

  factory VehicleDocumentModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleDocumentModelFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleDocumentModelToJson(this);

  VehicleDocumentEntity toEntity() {
    return VehicleDocumentEntity(
      id: id,
      vehicleId: vehicleId,
      vehicleNumber: vehicleNumber,
      documentType: documentType,
      originalFilename: originalFilename,
      storageReference: storageReference,
      contentType: contentType,
      fileSize: fileSize,
      issueDate: issueDate,
      expiryDate: expiryDate,
      expiryStatus: expiryStatus,
      daysUntilExpiry: daysUntilExpiry,
      expiryWarningDays: expiryWarningDays,
      status: status,
      uploadedBy: uploadedBy,
      uploadedAt: uploadedAt,
      updatedAt: updatedAt,
    );
  }
}

@JsonSerializable()
class VehicleDocumentPageModel {
  final List<VehicleDocumentModel> content;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool last;
  final bool hasNext;

  const VehicleDocumentPageModel({
    required this.content,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.last,
    this.hasNext = false,
  });

  factory VehicleDocumentPageModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleDocumentPageModelFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleDocumentPageModelToJson(this);

  VehicleDocumentPageEntity toEntity() {
    return VehicleDocumentPageEntity(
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
class VehicleDocumentSingleApiResponse {
  final bool success;
  final String? message;
  final VehicleDocumentModel? data;
  final String? timestamp;

  const VehicleDocumentSingleApiResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory VehicleDocumentSingleApiResponse.fromJson(Map<String, dynamic> json) =>
      _$VehicleDocumentSingleApiResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$VehicleDocumentSingleApiResponseToJson(this);
}

@JsonSerializable()
class VehicleDocumentPageApiResponse {
  final bool success;
  final String? message;
  final VehicleDocumentPageModel? data;
  final String? timestamp;

  const VehicleDocumentPageApiResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory VehicleDocumentPageApiResponse.fromJson(Map<String, dynamic> json) =>
      _$VehicleDocumentPageApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleDocumentPageApiResponseToJson(this);
}

@JsonSerializable()
class DocumentExpirySummaryModel {
  final int totalDocuments;
  final int noExpiryDate;
  final int expired;
  final int expiringSoon;
  final int valid;
  final int warningDays;
  final List<VehicleDocumentModel>? expiringSoonDocuments;

  const DocumentExpirySummaryModel({
    this.totalDocuments = 0,
    this.noExpiryDate = 0,
    this.expired = 0,
    this.expiringSoon = 0,
    this.valid = 0,
    this.warningDays = 30,
    this.expiringSoonDocuments,
  });

  factory DocumentExpirySummaryModel.fromJson(Map<String, dynamic> json) =>
      _$DocumentExpirySummaryModelFromJson(json);

  Map<String, dynamic> toJson() => _$DocumentExpirySummaryModelToJson(this);

  DocumentExpirySummaryEntity toEntity() {
    return DocumentExpirySummaryEntity(
      totalDocuments: totalDocuments,
      noExpiryDate: noExpiryDate,
      expired: expired,
      expiringSoon: expiringSoon,
      valid: valid,
      warningDays: warningDays,
      expiringSoonDocuments:
          (expiringSoonDocuments ?? const []).map((m) => m.toEntity()).toList(),
    );
  }
}

@JsonSerializable()
class DocumentExpirySummaryApiResponse {
  final bool success;
  final String? message;
  final DocumentExpirySummaryModel? data;
  final String? timestamp;

  const DocumentExpirySummaryApiResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory DocumentExpirySummaryApiResponse.fromJson(Map<String, dynamic> json) =>
      _$DocumentExpirySummaryApiResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$DocumentExpirySummaryApiResponseToJson(this);
}

@JsonSerializable()
class VehicleDocumentActionResponse {
  final bool success;
  final String? message;
  final String? timestamp;

  const VehicleDocumentActionResponse({
    required this.success,
    this.message,
    this.timestamp,
  });

  factory VehicleDocumentActionResponse.fromJson(Map<String, dynamic> json) =>
      _$VehicleDocumentActionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleDocumentActionResponseToJson(this);
}

@JsonSerializable()
class VehicleDocumentUpdateRequestModel {
  final String? documentType;
  final String? originalFilename;
  final String? issueDate;
  final String? expiryDate;
  final String? status;

  const VehicleDocumentUpdateRequestModel({
    this.documentType,
    this.originalFilename,
    this.issueDate,
    this.expiryDate,
    this.status,
  });

  factory VehicleDocumentUpdateRequestModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleDocumentUpdateRequestModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$VehicleDocumentUpdateRequestModelToJson(this);
}
