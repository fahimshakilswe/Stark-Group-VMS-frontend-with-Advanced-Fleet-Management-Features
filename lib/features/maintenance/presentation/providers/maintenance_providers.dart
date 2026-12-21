import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/error/failures.dart';
import 'package:stark_vms_frontend/core/network/dio_client.dart';
import 'package:stark_vms_frontend/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:stark_vms_frontend/features/maintenance/data/datasources/maintenance_api_service.dart';
import 'package:stark_vms_frontend/features/maintenance/data/datasources/maintenance_remote_datasource.dart';
import 'package:stark_vms_frontend/features/maintenance/data/repositories/maintenance_repository_impl.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/entities/maintenance_record_entity.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/repositories/maintenance_repository.dart';

final maintenanceApiServiceProvider = Provider<MaintenanceApiService>((ref) {
  return MaintenanceApiService(ref.watch(dioProvider));
});

final maintenanceRemoteDataSourceProvider =
    Provider<MaintenanceRemoteDataSource>((ref) {
  return MaintenanceRemoteDataSourceImpl(ref.watch(maintenanceApiServiceProvider));
});

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>((ref) {
  return MaintenanceRepositoryImpl(
    ref.watch(maintenanceRemoteDataSourceProvider),
  );
});

class MaintenanceHistoryState {
  final MaintenanceHistoryEntity? history;
  final int currentPage;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool isLast;
  final bool isLoading;
  final bool isMutating;
  final bool hasLoadedOnce;
  final String? errorMessage;
  final String? maintenanceTypeFilter;
  final String? fromDateFilter;
  final String? toDateFilter;
  final String sortBy;
  final String sortDir;

  const MaintenanceHistoryState({
    this.history,
    this.currentPage = 0,
    this.pageSize = 10,
    this.totalElements = 0,
    this.totalPages = 0,
    this.isLast = true,
    this.isLoading = false,
    this.isMutating = false,
    this.hasLoadedOnce = false,
    this.errorMessage,
    this.maintenanceTypeFilter,
    this.fromDateFilter,
    this.toDateFilter,
    this.sortBy = 'serviceDate',
    this.sortDir = 'desc',
  });

  List<MaintenanceRecordEntity> get records => history?.records.content ?? const [];
  bool get isInitialLoading => isLoading && !hasLoadedOnce;
  bool get hasActiveFilters =>
      maintenanceTypeFilter != null ||
      fromDateFilter != null ||
      toDateFilter != null;

  int get startItem => (totalElements == 0 || records.isEmpty)
      ? 0
      : (currentPage * pageSize) + 1;
  int get endItem => (totalElements == 0 || records.isEmpty)
      ? 0
      : (currentPage * pageSize) + records.length;
  int get displayPage => currentPage + 1;
  int get displayTotalPages => totalPages > 0 ? totalPages : 1;
  bool get canGoPrevious => !isLoading && currentPage > 0;
  bool get canGoNext => !isLoading && !isLast && (currentPage + 1 < totalPages);

  MaintenanceHistoryState copyWith({
    MaintenanceHistoryEntity? history,
    int? currentPage,
    int? pageSize,
    int? totalElements,
    int? totalPages,
    bool? isLast,
    bool? isLoading,
    bool? isMutating,
    bool? hasLoadedOnce,
    String? errorMessage,
    bool clearError = false,
    String? Function()? maintenanceTypeFilter,
    String? Function()? fromDateFilter,
    String? Function()? toDateFilter,
    String? sortBy,
    String? sortDir,
  }) {
    return MaintenanceHistoryState(
      history: history ?? this.history,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      isLast: isLast ?? this.isLast,
      isLoading: isLoading ?? this.isLoading,
      isMutating: isMutating ?? this.isMutating,
      hasLoadedOnce: hasLoadedOnce ?? this.hasLoadedOnce,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      maintenanceTypeFilter: maintenanceTypeFilter != null
          ? maintenanceTypeFilter()
          : this.maintenanceTypeFilter,
      fromDateFilter:
          fromDateFilter != null ? fromDateFilter() : this.fromDateFilter,
      toDateFilter: toDateFilter != null ? toDateFilter() : this.toDateFilter,
      sortBy: sortBy ?? this.sortBy,
      sortDir: sortDir ?? this.sortDir,
    );
  }
}

final maintenanceHistoryProvider = NotifierProvider.autoDispose
    .family<MaintenanceHistoryNotifier, MaintenanceHistoryState, int>(
  MaintenanceHistoryNotifier.new,
);

class MaintenanceHistoryNotifier extends Notifier<MaintenanceHistoryState> {
  MaintenanceHistoryNotifier(this.vehicleId);

  final int vehicleId;
  int _requestSeq = 0;

  @override
  MaintenanceHistoryState build() {
    Future.microtask(() {
      if (ref.mounted && _requestSeq == 0) loadPage(0);
    });
    return const MaintenanceHistoryState(isLoading: true);
  }

  Future<void> loadPage(int page) async {
    if (!ref.mounted) return;
    final safePage = page < 0 ? 0 : page;
    final reqId = ++_requestSeq;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(maintenanceRepositoryProvider);
      final history = await repo.getMaintenanceHistory(
        vehicleId,
        maintenanceType: state.maintenanceTypeFilter,
        fromDate: state.fromDateFilter,
        toDate: state.toDateFilter,
        page: safePage,
        size: state.pageSize,
        sortBy: state.sortBy,
        sortDir: state.sortDir,
      );
      if (!ref.mounted || reqId != _requestSeq) return;

      final recordsPage = history.records;
      if (safePage > 0 &&
          recordsPage.content.isEmpty &&
          recordsPage.totalElements > 0) {
        final fallback = (recordsPage.totalPages > 0
                ? recordsPage.totalPages - 1
                : safePage - 1)
            .clamp(0, safePage - 1);
        await loadPage(fallback);
        return;
      }

      state = state.copyWith(
        history: history,
        currentPage: recordsPage.pageNumber,
        totalElements: recordsPage.totalElements,
        totalPages: recordsPage.totalPages,
        isLast: recordsPage.isLast,
        isLoading: false,
        hasLoadedOnce: true,
        clearError: true,
      );
    } on Failure catch (f) {
      if (!ref.mounted || reqId != _requestSeq) return;
      state = state.copyWith(
        isLoading: false,
        hasLoadedOnce: true,
        errorMessage: f.message,
      );
    } catch (e) {
      if (!ref.mounted || reqId != _requestSeq) return;
      state = state.copyWith(
        isLoading: false,
        hasLoadedOnce: true,
        errorMessage: 'Failed to load maintenance history.',
      );
    }
  }

  void setMaintenanceTypeFilter(String? type) {
    final clean = (type == null || type == 'ALL' || type.isEmpty) ? null : type;
    if (clean == state.maintenanceTypeFilter) return;
    state = state.copyWith(maintenanceTypeFilter: () => clean, currentPage: 0);
    loadPage(0);
  }

  void setDateRange(String? fromDate, String? toDate) {
    if (fromDate == state.fromDateFilter && toDate == state.toDateFilter) {
      return;
    }
    state = state.copyWith(
      fromDateFilter: () => fromDate,
      toDateFilter: () => toDate,
      currentPage: 0,
    );
    loadPage(0);
  }

  void setSort(String field, String dir) {
    if (state.sortBy == field && state.sortDir == dir) return;
    state = state.copyWith(sortBy: field, sortDir: dir, currentPage: 0);
    loadPage(0);
  }

  void resetFilters() {
    state = state.copyWith(
      maintenanceTypeFilter: () => null,
      fromDateFilter: () => null,
      toDateFilter: () => null,
      currentPage: 0,
    );
    loadPage(0);
  }

  Future<void> refresh() => loadPage(state.currentPage);
  void nextPage() {
    if (!state.canGoNext) return;
    loadPage(state.currentPage + 1);
  }

  void previousPage() {
    if (!state.canGoPrevious) return;
    loadPage(state.currentPage - 1);
  }

  Future<String?> createRecord({
    required String serviceDate,
    required String maintenanceType,
    required double cost,
    String? workshop,
    String? description,
  }) async {
    if (!ref.mounted) return 'Screen is no longer active.';
    if (state.isMutating) return 'Another operation is in progress.';
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      final repo = ref.read(maintenanceRepositoryProvider);
      await repo.createMaintenance(
        vehicleId: vehicleId,
        serviceDate: serviceDate,
        maintenanceType: maintenanceType,
        cost: cost,
        workshop: workshop,
        description: description,
      );
      if (!ref.mounted) return null;
      state = state.copyWith(isMutating: false);
      ref.invalidate(dashboardSummaryProvider);
      await loadPage(0);
      return null;
    } on Failure catch (f) {
      if (ref.mounted) {
        state = state.copyWith(isMutating: false, errorMessage: f.message);
      }
      return f.message;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(
          isMutating: false,
          errorMessage: 'Failed to save maintenance record.',
        );
      }
      return 'Failed to save maintenance record.';
    }
  }

  Future<String?> updateRecord({
    required int maintenanceId,
    required String serviceDate,
    required String maintenanceType,
    required double cost,
    String? workshop,
    String? description,
  }) async {
    if (!ref.mounted) return 'Screen is no longer active.';
    if (state.isMutating) return 'Another operation is in progress.';
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      final repo = ref.read(maintenanceRepositoryProvider);
      await repo.updateMaintenance(
        vehicleId: vehicleId,
        maintenanceId: maintenanceId,
        serviceDate: serviceDate,
        maintenanceType: maintenanceType,
        cost: cost,
        workshop: workshop,
        description: description,
      );
      if (!ref.mounted) return null;
      state = state.copyWith(isMutating: false);
      ref.invalidate(dashboardSummaryProvider);
      await refresh();
      return null;
    } on Failure catch (f) {
      if (ref.mounted) {
        state = state.copyWith(isMutating: false, errorMessage: f.message);
      }
      return f.message;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(
          isMutating: false,
          errorMessage: 'Failed to update maintenance record.',
        );
      }
      return 'Failed to update maintenance record.';
    }
  }

  Future<String?> deleteRecord(int maintenanceId) async {
    if (!ref.mounted) return 'Screen is no longer active.';
    if (state.isMutating) return 'Another operation is in progress.';
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      final repo = ref.read(maintenanceRepositoryProvider);
      await repo.deleteMaintenance(vehicleId, maintenanceId);
      if (!ref.mounted) return null;
      state = state.copyWith(isMutating: false);
      ref.invalidate(dashboardSummaryProvider);
      if (state.records.length <= 1 && state.currentPage > 0) {
        await loadPage(state.currentPage - 1);
      } else {
        await refresh();
      }
      return null;
    } on Failure catch (f) {
      if (ref.mounted) {
        state = state.copyWith(isMutating: false, errorMessage: f.message);
      }
      return f.message;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(
          isMutating: false,
          errorMessage: 'Failed to delete maintenance record.',
        );
      }
      return 'Failed to delete maintenance record.';
    }
  }
}

/// Single maintenance record detail provider.
final maintenanceRecordDetailProvider = FutureProvider.autoDispose
    .family<MaintenanceRecordEntity, ({int vehicleId, int maintenanceId})>(
        (ref, args) async {
  final repo = ref.watch(maintenanceRepositoryProvider);
  return repo.getMaintenance(args.vehicleId, args.maintenanceId);
});
