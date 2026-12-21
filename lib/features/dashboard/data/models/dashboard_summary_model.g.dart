// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DashboardSummaryModel _$DashboardSummaryModelFromJson(
  Map<String, dynamic> json,
) => DashboardSummaryModel(
  totalVehicles: (json['totalVehicles'] as num?)?.toInt() ?? 0,
  activeVehicles: (json['activeVehicles'] as num?)?.toInt() ?? 0,
  inactiveVehicles: (json['inactiveVehicles'] as num?)?.toInt() ?? 0,
  maintenanceVehicles: (json['maintenanceVehicles'] as num?)?.toInt() ?? 0,
  availableVehicles: (json['availableVehicles'] as num?)?.toInt() ?? 0,
  totalDocuments: (json['totalDocuments'] as num?)?.toInt() ?? 0,
  expiredDocuments: (json['expiredDocuments'] as num?)?.toInt() ?? 0,
  expiringSoonDocuments: (json['expiringSoonDocuments'] as num?)?.toInt() ?? 0,
  noExpiryDateDocuments: (json['noExpiryDateDocuments'] as num?)?.toInt() ?? 0,
  validDocuments: (json['validDocuments'] as num?)?.toInt() ?? 0,
  documentExpiryWarningDays:
      (json['documentExpiryWarningDays'] as num?)?.toInt() ?? 30,
  totalMaintenanceRecords:
      (json['totalMaintenanceRecords'] as num?)?.toInt() ?? 0,
  totalMaintenanceCost: (json['totalMaintenanceCost'] as num?)?.toDouble() ?? 0,
  averageMaintenanceCost:
      (json['averageMaintenanceCost'] as num?)?.toDouble() ?? 0,
  maintenanceCostByType: json['maintenanceCostByType'] as Map<String, dynamic>?,
  monthlyMaintenanceCost:
      json['monthlyMaintenanceCost'] as Map<String, dynamic>?,
  totalDrivers: (json['totalDrivers'] as num?)?.toInt() ?? 0,
  activeDrivers: (json['activeDrivers'] as num?)?.toInt() ?? 0,
  nonActiveDrivers: (json['nonActiveDrivers'] as num?)?.toInt() ?? 0,
  driversWithExpiredLicence:
      (json['driversWithExpiredLicence'] as num?)?.toInt() ?? 0,
  vehiclesWithAssignedDriver:
      (json['vehiclesWithAssignedDriver'] as num?)?.toInt() ?? 0,
  asOfDate: json['asOfDate'] as String?,
);

Map<String, dynamic> _$DashboardSummaryModelToJson(
  DashboardSummaryModel instance,
) => <String, dynamic>{
  'totalVehicles': instance.totalVehicles,
  'activeVehicles': instance.activeVehicles,
  'inactiveVehicles': instance.inactiveVehicles,
  'maintenanceVehicles': instance.maintenanceVehicles,
  'availableVehicles': instance.availableVehicles,
  'totalDocuments': instance.totalDocuments,
  'expiredDocuments': instance.expiredDocuments,
  'expiringSoonDocuments': instance.expiringSoonDocuments,
  'noExpiryDateDocuments': instance.noExpiryDateDocuments,
  'validDocuments': instance.validDocuments,
  'documentExpiryWarningDays': instance.documentExpiryWarningDays,
  'totalMaintenanceRecords': instance.totalMaintenanceRecords,
  'totalMaintenanceCost': instance.totalMaintenanceCost,
  'averageMaintenanceCost': instance.averageMaintenanceCost,
  'maintenanceCostByType': instance.maintenanceCostByType,
  'monthlyMaintenanceCost': instance.monthlyMaintenanceCost,
  'totalDrivers': instance.totalDrivers,
  'activeDrivers': instance.activeDrivers,
  'nonActiveDrivers': instance.nonActiveDrivers,
  'driversWithExpiredLicence': instance.driversWithExpiredLicence,
  'vehiclesWithAssignedDriver': instance.vehiclesWithAssignedDriver,
  'asOfDate': instance.asOfDate,
};
