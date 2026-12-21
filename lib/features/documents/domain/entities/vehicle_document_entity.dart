/// Domain entity for a vehicle document (`VehicleDocumentResponse`).
class VehicleDocumentEntity {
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

  /// Authoritative expiry status computed by the backend.
  final String expiryStatus;
  final int? daysUntilExpiry;
  final int expiryWarningDays;
  final String status;
  final String? uploadedBy;
  final String? uploadedAt;
  final String? updatedAt;

  const VehicleDocumentEntity({
    required this.id,
    required this.vehicleId,
    this.vehicleNumber,
    required this.documentType,
    required this.originalFilename,
    required this.storageReference,
    required this.contentType,
    this.fileSize,
    this.issueDate,
    this.expiryDate,
    required this.expiryStatus,
    this.daysUntilExpiry,
    this.expiryWarningDays = 30,
    required this.status,
    this.uploadedBy,
    this.uploadedAt,
    this.updatedAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VehicleDocumentEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Paginated page of vehicle documents.
class VehicleDocumentPageEntity {
  final List<VehicleDocumentEntity> content;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool isLast;
  final bool hasNext;

  const VehicleDocumentPageEntity({
    required this.content,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.isLast,
    this.hasNext = false,
  });

  static const empty = VehicleDocumentPageEntity(
    content: [],
    pageNumber: 0,
    pageSize: 10,
    totalElements: 0,
    totalPages: 0,
    isLast: true,
    hasNext: false,
  );
}

/// Expiry summary response (`DocumentExpirySummaryResponse`).
class DocumentExpirySummaryEntity {
  final int totalDocuments;
  final int noExpiryDate;
  final int expired;
  final int expiringSoon;
  final int valid;
  final int warningDays;
  final List<VehicleDocumentEntity> expiringSoonDocuments;

  const DocumentExpirySummaryEntity({
    this.totalDocuments = 0,
    this.noExpiryDate = 0,
    this.expired = 0,
    this.expiringSoon = 0,
    this.valid = 0,
    this.warningDays = 30,
    this.expiringSoonDocuments = const [],
  });
}

/// Downloaded document payload.
class DownloadedDocumentEntity {
  final List<int> bytes;
  final String filename;
  final String contentType;

  const DownloadedDocumentEntity({
    required this.bytes,
    required this.filename,
    required this.contentType,
  });
}
