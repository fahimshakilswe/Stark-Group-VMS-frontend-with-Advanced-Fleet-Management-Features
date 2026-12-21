import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/error/failures.dart';
import 'package:stark_vms_frontend/core/network/dio_client.dart';
import 'package:stark_vms_frontend/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:stark_vms_frontend/features/drivers/data/datasources/driver_api_service.dart';
import 'package:stark_vms_frontend/features/drivers/data/datasources/driver_remote_datasource.dart';
import 'package:stark_vms_frontend/features/drivers/data/repositories/driver_repository_impl.dart';
import 'package:stark_vms_frontend/features/drivers/domain/entities/driver_entity.dart';
import 'package:stark_vms_frontend/features/drivers/domain/repositories/driver_repository.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/driver_state.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/entities/vehicle_entity.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/providers/vehicle_providers.dart';

final driverApiServiceProvider = Provider<DriverApiService>((ref) {
  return DriverApiService(ref.watch(dioProvider));
});

final driverRemoteDataSourceProvider = Provider<DriverRemoteDataSource>((ref) {
  return DriverRemoteDataSourceImpl(ref.watch(driverApiServiceProvider));
});

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  return DriverRepositoryImpl(ref.watch(driverRemoteDataSourceProvider));
});

/// Single driver details fetched from `GET /drivers/{id}`.
final driverDetailProvider =
    FutureProvider.autoDispose.family<DriverEntity, int>((ref, id) async {
  final repo = ref.watch(driverRepositoryProvider);
  return repo.getDriver(id);
});

/// Vehicles currently assigned to a driver (`GET /drivers/{id}/vehicles`).
final driverVehiclesProvider =
    FutureProvider.autoDispose.family<List<VehicleEntity>, int>((ref, id) async {
  final repo = ref.watch(driverRepositoryProvider);
  return repo.getDriverVehicles(id);
});

/// Paginated driver list with debounced search and status filter.
final driverListProvider =
    NotifierProvider<DriverListNotifier, DriverListState>(DriverListNotifier.new);

class DriverListNotifier extends Notifier<DriverListState> {
  static const Duration _searchDebounce = Duration(milliseconds: 450);

  Timer? _searchTimer;
  int _requestSeq = 0;

  @override
  DriverListState build() {
    ref.onDispose(() => _searchTimer?.cancel());
    Future.microtask(() {
      if (ref.mounted && _requestSeq == 0) loadPage(0);
    });
    return const DriverListState(isLoading: true);
  }

  Future<void> loadPage(int page) async {
    if (!ref.mounted) return;
    final safePage = page < 0 ? 0 : page;
    final reqId = ++_requestSeq;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(driverRepositoryProvider);
      final pageData = await repo.getDrivers(
        search: state.searchQuery,
        status: state.statusFilter,
        page: safePage,
        size: state.pageSize,
        sortBy: state.sortBy,
        sortDir: state.sortDir,
      );
      if (!ref.mounted || reqId != _requestSeq) return;

      if (safePage > 0 &&
          pageData.content.isEmpty &&
          pageData.totalElements > 0) {
        final fallback =
            (pageData.totalPages > 0 ? pageData.totalPages - 1 : safePage - 1)
                .clamp(0, safePage - 1);
        await loadPage(fallback);
        return;
      }

      state = state.copyWith(
        drivers: pageData.content,
        currentPage: pageData.pageNumber,
        totalElements: pageData.totalElements,
        totalPages: pageData.totalPages,
        isLast: pageData.isLast,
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
        errorMessage: 'Failed to load drivers.',
      );
    }
  }

  void onSearchChanged(String raw) {
    _searchTimer?.cancel();
    final trimmed = raw.trim();
    if (trimmed == state.searchQuery) return;
    _searchTimer = Timer(_searchDebounce, () {
      state = state.copyWith(searchQuery: trimmed, currentPage: 0);
      loadPage(0);
    });
  }

  void clearSearch() {
    _searchTimer?.cancel();
    if (state.searchQuery.isEmpty) return;
    state = state.copyWith(searchQuery: '', currentPage: 0);
    loadPage(0);
  }

  void setStatusFilter(String? status) {
    final clean = (status == null || status == 'ALL' || status.isEmpty)
        ? null
        : status;
    if (clean == state.statusFilter) return;
    state = state.copyWith(statusFilter: () => clean, currentPage: 0);
    loadPage(0);
  }

  void setPageSize(int size) {
    if (size < 1 || size > 100 || size == state.pageSize) return;
    state = state.copyWith(pageSize: size, currentPage: 0);
    loadPage(0);
  }

  void resetFilters() {
    _searchTimer?.cancel();
    state = DriverListState(
      pageSize: state.pageSize,
      isLoading: true,
      hasLoadedOnce: false,
    );
    loadPage(0);
  }

  Future<void> refresh() => loadPage(state.currentPage);
  Future<void> onDriverDeleted() {
    if (state.drivers.length <= 1 && state.currentPage > 0) {
      return loadPage(state.currentPage - 1);
    }
    return loadPage(state.currentPage);
  }

  void nextPage() {
    if (!state.canGoNext) return;
    loadPage(state.currentPage + 1);
  }

  void previousPage() {
    if (!state.canGoPrevious) return;
    loadPage(state.currentPage - 1);
  }
}

/// Notifier for driver CRUD operations.
final driverFormNotifierProvider =
    NotifierProvider<DriverFormNotifier, DriverFormState>(DriverFormNotifier.new);

class DriverFormNotifier extends Notifier<DriverFormState> {
  @override
  DriverFormState build() => const DriverFormState();

  Future<String?> createDriver({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String licenceNumber,
    required String licenceExpiryDate,
    String? address,
    required String status,
  }) async {
    if (state.isSaving) return 'Another operation is in progress.';
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final repo = ref.read(driverRepositoryProvider);
      final created = await repo.createDriver(
        fullName: fullName,
        phoneNumber: phoneNumber,
        email: email,
        licenceNumber: licenceNumber,
        licenceExpiryDate: licenceExpiryDate,
        address: address,
        status: status,
      );
      state = state.copyWith(
        isSaving: false,
        isSuccess: true,
        driver: created,
        clearError: true,
      );
      ref.invalidate(dashboardSummaryProvider);
      await ref.read(driverListProvider.notifier).loadPage(0);
      return null;
    } on Failure catch (f) {
      if (ref.mounted) {
        state = state.copyWith(isSaving: false, errorMessage: f.message);
      }
      return f.message;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to create driver.',
        );
      }
      return 'Failed to create driver.';
    }
  }

  Future<String?> updateDriver({
    required int id,
    required String fullName,
    required String phoneNumber,
    required String email,
    required String licenceNumber,
    required String licenceExpiryDate,
    String? address,
    required String status,
  }) async {
    if (state.isSaving) return 'Another operation is in progress.';
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final repo = ref.read(driverRepositoryProvider);
      final updated = await repo.updateDriver(
        id: id,
        fullName: fullName,
        phoneNumber: phoneNumber,
        email: email,
        licenceNumber: licenceNumber,
        licenceExpiryDate: licenceExpiryDate,
        address: address,
        status: status,
      );
      state = state.copyWith(
        isSaving: false,
        isSuccess: true,
        driver: updated,
        clearError: true,
      );
      ref.invalidate(dashboardSummaryProvider);
      ref.invalidate(driverDetailProvider(id));
      ref.invalidate(driverVehiclesProvider(id));
      ref.invalidate(vehicleListProvider);
      await ref.read(driverListProvider.notifier).refresh();
      return null;
    } on Failure catch (f) {
      if (ref.mounted) {
        state = state.copyWith(isSaving: false, errorMessage: f.message);
      }
      return f.message;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to update driver.',
        );
      }
      return 'Failed to update driver.';
    }
  }

  Future<String?> deleteDriver(int id) async {
    if (state.isSaving) return 'Another operation is in progress.';
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final repo = ref.read(driverRepositoryProvider);
      await repo.deleteDriver(id);
      state = state.copyWith(isSaving: false, clearError: true);
      ref.invalidate(dashboardSummaryProvider);
      await ref.read(driverListProvider.notifier).onDriverDeleted();
      return null;
    } on Failure catch (f) {
      if (ref.mounted) {
        state = state.copyWith(isSaving: false, errorMessage: f.message);
      }
      return f.message;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to delete driver.',
        );
      }
      return 'Failed to delete driver.';
    }
  }

  void reset() => state = const DriverFormState();
}
