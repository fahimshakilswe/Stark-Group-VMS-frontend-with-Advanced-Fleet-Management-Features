/// Domain entity for a maintenance record (`MaintenanceRecordResponse`).
class MaintenanceRecordEntity {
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

  const MaintenanceRecordEntity({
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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MaintenanceRecordEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Paginated maintenance records page.
class MaintenanceRecordPageEntity {
  final List<MaintenanceRecordEntity> content;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool isLast;
  final bool hasNext;

  const MaintenanceRecordPageEntity({
    required this.content,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.isLast,
    this.hasNext = false,
  });

  static const empty = MaintenanceRecordPageEntity(
    content: [],
    pageNumber: 0,
    pageSize: 10,
    totalElements: 0,
    totalPages: 0,
    isLast: true,
  );
}

/// Paginated maintenance history with summary statistics (`MaintenanceHistoryResponse`).
class MaintenanceHistoryEntity {
  final int vehicleId;
  final String? vehicleNumber;
  final MaintenanceRecordPageEntity records;
  final int totalRecords;
  final double totalCost;
  final double averageCost;
  final String? earliestServiceDate;
  final String? latestServiceDate;
  final Map<String, double> costByType;

  const MaintenanceHistoryEntity({
    required this.vehicleId,
    this.vehicleNumber,
    required this.records,
    this.totalRecords = 0,
    this.totalCost = 0,
    this.averageCost = 0,
    this.earliestServiceDate,
    this.latestServiceDate,
    this.costByType = const {},
  });

  static const empty = MaintenanceHistoryEntity(
    vehicleId: 0,
    records: MaintenanceRecordPageEntity.empty,
  );
}
