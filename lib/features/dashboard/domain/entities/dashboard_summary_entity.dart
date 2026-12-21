/// Domain entity mirroring the backend `DashboardSummaryResponse` DTO.
class DashboardSummaryEntity {
  final int totalVehicles;
  final int activeVehicles;
  final int inactiveVehicles;
  final int maintenanceVehicles;
  final int availableVehicles;

  final int totalDocuments;
  final int expiredDocuments;
  final int expiringSoonDocuments;
  final int noExpiryDateDocuments;
  final int validDocuments;
  final int documentExpiryWarningDays;

  final int totalMaintenanceRecords;
  final double totalMaintenanceCost;
  final double averageMaintenanceCost;
  final Map<String, double> maintenanceCostByType;
  final Map<String, double> monthlyMaintenanceCost;

  final int totalDrivers;
  final int activeDrivers;
  final int nonActiveDrivers;
  final int driversWithExpiredLicence;
  final int vehiclesWithAssignedDriver;

  final String? asOfDate;

  const DashboardSummaryEntity({
    this.totalVehicles = 0,
    this.activeVehicles = 0,
    this.inactiveVehicles = 0,
    this.maintenanceVehicles = 0,
    this.availableVehicles = 0,
    this.totalDocuments = 0,
    this.expiredDocuments = 0,
    this.expiringSoonDocuments = 0,
    this.noExpiryDateDocuments = 0,
    this.validDocuments = 0,
    this.documentExpiryWarningDays = 30,
    this.totalMaintenanceRecords = 0,
    this.totalMaintenanceCost = 0,
    this.averageMaintenanceCost = 0,
    this.maintenanceCostByType = const {},
    this.monthlyMaintenanceCost = const {},
    this.totalDrivers = 0,
    this.activeDrivers = 0,
    this.nonActiveDrivers = 0,
    this.driversWithExpiredLicence = 0,
    this.vehiclesWithAssignedDriver = 0,
    this.asOfDate,
  });
}
