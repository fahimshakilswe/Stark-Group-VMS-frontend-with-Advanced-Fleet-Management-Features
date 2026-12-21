import 'package:stark_vms_frontend/features/dashboard/domain/entities/dashboard_summary_entity.dart';

abstract class DashboardRepository {
  Future<DashboardSummaryEntity> getSummary();
}
