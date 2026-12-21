import 'package:stark_vms_frontend/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:stark_vms_frontend/features/dashboard/domain/repositories/dashboard_repository.dart';

class GetDashboardSummaryUseCase {
  final DashboardRepository _repository;

  GetDashboardSummaryUseCase(this._repository);

  Future<DashboardSummaryEntity> call() => _repository.getSummary();
}
