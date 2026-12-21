import 'package:json_annotation/json_annotation.dart';
import 'package:stark_vms_frontend/features/dashboard/domain/entities/dashboard_summary_entity.dart';

part 'dashboard_summary_model.g.dart';

@JsonSerializable()
class DashboardSummaryModel {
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
  final Map<String, dynamic>? maintenanceCostByType;
  final Map<String, dynamic>? monthlyMaintenanceCost;

  final int totalDrivers;
  final int activeDrivers;
  final int nonActiveDrivers;
  final int driversWithExpiredLicence;
  final int vehiclesWithAssignedDriver;

  final String? asOfDate;

  const DashboardSummaryModel({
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
    this.maintenanceCostByType,
    this.monthlyMaintenanceCost,
    this.totalDrivers = 0,
    this.activeDrivers = 0,
    this.nonActiveDrivers = 0,
    this.driversWithExpiredLicence = 0,
    this.vehiclesWithAssignedDriver = 0,
    this.asOfDate,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$DashboardSummaryModelFromJson(json);

  Map<String, dynamic> toJson() => _$DashboardSummaryModelToJson(this);

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  static Map<String, double> _toDoubleMap(Map<String, dynamic>? raw) {
    if (raw == null) return const {};
    return raw.map((key, value) => MapEntry(key, _toDouble(value)));
  }

  DashboardSummaryEntity toEntity() {
    return DashboardSummaryEntity(
      totalVehicles: totalVehicles,
      activeVehicles: activeVehicles,
      inactiveVehicles: inactiveVehicles,
      maintenanceVehicles: maintenanceVehicles,
      availableVehicles: availableVehicles,
      totalDocuments: totalDocuments,
      expiredDocuments: expiredDocuments,
      expiringSoonDocuments: expiringSoonDocuments,
      noExpiryDateDocuments: noExpiryDateDocuments,
      validDocuments: validDocuments,
      documentExpiryWarningDays: documentExpiryWarningDays,
      totalMaintenanceRecords: totalMaintenanceRecords,
      totalMaintenanceCost: totalMaintenanceCost,
      averageMaintenanceCost: averageMaintenanceCost,
      maintenanceCostByType: _toDoubleMap(maintenanceCostByType),
      monthlyMaintenanceCost: _toDoubleMap(monthlyMaintenanceCost),
      totalDrivers: totalDrivers,
      activeDrivers: activeDrivers,
      nonActiveDrivers: nonActiveDrivers,
      driversWithExpiredLicence: driversWithExpiredLicence,
      vehiclesWithAssignedDriver: vehiclesWithAssignedDriver,
      asOfDate: asOfDate,
    );
  }
}
