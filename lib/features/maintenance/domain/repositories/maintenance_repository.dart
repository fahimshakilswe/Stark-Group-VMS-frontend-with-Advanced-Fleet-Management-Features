import 'package:stark_vms_frontend/features/maintenance/domain/entities/maintenance_record_entity.dart';

abstract class MaintenanceRepository {
  Future<MaintenanceRecordEntity> createMaintenance({
    required int vehicleId,
    required String serviceDate,
    required String maintenanceType,
    required double cost,
    String? workshop,
    String? description,
  });

  Future<MaintenanceRecordPageEntity> listMaintenance(
    int vehicleId, {
    String? maintenanceType,
    String? fromDate,
    String? toDate,
    int page = 0,
    int size = 10,
    String sortBy = 'serviceDate',
    String sortDir = 'desc',
  });

  Future<MaintenanceRecordEntity> getMaintenance(
      int vehicleId, int maintenanceId);

  Future<MaintenanceRecordEntity> updateMaintenance({
    required int vehicleId,
    required int maintenanceId,
    required String serviceDate,
    required String maintenanceType,
    required double cost,
    String? workshop,
    String? description,
  });

  Future<void> deleteMaintenance(int vehicleId, int maintenanceId);

  Future<MaintenanceHistoryEntity> getMaintenanceHistory(
    int vehicleId, {
    String? maintenanceType,
    String? fromDate,
    String? toDate,
    int page = 0,
    int size = 10,
    String sortBy = 'serviceDate',
    String sortDir = 'desc',
  });
}
