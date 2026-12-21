import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/network/dio_client.dart';
import 'package:stark_vms_frontend/features/dashboard/data/datasources/dashboard_api_service.dart';
import 'package:stark_vms_frontend/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:stark_vms_frontend/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:stark_vms_frontend/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:stark_vms_frontend/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:stark_vms_frontend/features/dashboard/domain/usecases/get_dashboard_summary_usecase.dart';

final dashboardApiServiceProvider = Provider<DashboardApiService>((ref) {
  return DashboardApiService(ref.watch(dioProvider));
});

final dashboardRemoteDataSourceProvider =
    Provider<DashboardRemoteDataSource>((ref) {
  return DashboardRemoteDataSourceImpl(ref.watch(dashboardApiServiceProvider));
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepositoryImpl(
    ref.watch(dashboardRemoteDataSourceProvider),
  );
});

final getDashboardSummaryUseCaseProvider =
    Provider<GetDashboardSummaryUseCase>((ref) {
  return GetDashboardSummaryUseCase(ref.watch(dashboardRepositoryProvider));
});

/// Live dashboard summary fetched directly from `GET /dashboard/summary`.
final dashboardSummaryProvider =
    FutureProvider.autoDispose<DashboardSummaryEntity>((ref) async {
  final useCase = ref.watch(getDashboardSummaryUseCaseProvider);
  return useCase();
});
