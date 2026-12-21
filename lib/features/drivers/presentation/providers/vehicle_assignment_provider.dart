import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/error/failures.dart';
import 'package:stark_vms_frontend/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:stark_vms_frontend/features/drivers/domain/entities/driver_entity.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/driver_providers.dart';
import 'package:stark_vms_frontend/features/mock_data/mock_data_seeder.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/providers/vehicle_providers.dart';

class VehicleAssignmentState {
  final DriverAssignmentEntity? currentAssignment;
  final List<DriverAssignmentEntity> history;
  final bool isLoading;
  final bool isMutating;
  final bool hasLoadedOnce;
  final String? errorMessage;

  const VehicleAssignmentState({
    this.currentAssignment,
    this.history = const [],
    this.isLoading = false,
    this.isMutating = false,
    this.hasLoadedOnce = false,
    this.errorMessage,
  });

  VehicleAssignmentState copyWith({
    DriverAssignmentEntity? currentAssignment,
    bool clearCurrent = false,
    List<DriverAssignmentEntity>? history,
    bool? isLoading,
    bool? isMutating,
    bool? hasLoadedOnce,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VehicleAssignmentState(
      currentAssignment:
          clearCurrent ? null : (currentAssignment ?? this.currentAssignment),
      history: history ?? this.history,
      isLoading: isLoading ?? this.isLoading,
      isMutating: isMutating ?? this.isMutating,
      hasLoadedOnce: hasLoadedOnce ?? this.hasLoadedOnce,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final vehicleAssignmentProvider = NotifierProvider.autoDispose
    .family<VehicleAssignmentNotifier, VehicleAssignmentState, int>(
  VehicleAssignmentNotifier.new,
);

class VehicleAssignmentNotifier extends Notifier<VehicleAssignmentState> {
  VehicleAssignmentNotifier(this.vehicleId);

  final int vehicleId;

  @override
  VehicleAssignmentState build() {
    Future.microtask(() {
      if (ref.mounted) load();
    });
    return const VehicleAssignmentState(isLoading: true);
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(driverRepositoryProvider);
      final results = await Future.wait([
        repo.getCurrentAssignment(vehicleId),
        repo.getAssignmentHistory(vehicleId),
      ]);
      if (!ref.mounted) return;
      final current = results[0] as DriverAssignmentEntity?;
      final history = results[1] as List<DriverAssignmentEntity>;
      state = state.copyWith(
        currentAssignment: current,
        clearCurrent: current == null,
        history: history,
        isLoading: false,
        hasLoadedOnce: true,
        clearError: true,
      );
    } on Failure catch (f) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        hasLoadedOnce: true,
        errorMessage: f.message,
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        hasLoadedOnce: true,
        errorMessage: 'Failed to load driver assignment.',
      );
    }
  }

  /// Loads active, non-expired drivers eligible for assignment.
  Future<List<DriverEntity>> loadAssignableDrivers() async {
    final repo = ref.read(driverRepositoryProvider);
    final page = await repo.getDrivers(status: 'ACTIVE', page: 0, size: 100);
    return page.content.where((d) => !d.licenceExpired).toList();
  }

  Future<void> seedAssignableDriversIfEmpty() async {
    final repo = ref.read(driverRepositoryProvider);
    final page = await repo.getDrivers(page: 0, size: 1);
    if (page.totalElements == 0) {
      await ref.read(mockDataSeederProvider).ensureMockDrivers();
    }
  }

  Future<String?> assignOrChange({
    required int driverId,
    String? startDate,
    required bool isChange,
  }) async {
    if (state.isMutating) return 'Another operation is in progress.';
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      final repo = ref.read(driverRepositoryProvider);
      if (isChange) {
        await repo.changeDriver(
            vehicleId: vehicleId, driverId: driverId, startDate: startDate);
      } else {
        await repo.assignDriver(
            vehicleId: vehicleId, driverId: driverId, startDate: startDate);
      }
      if (!ref.mounted) return null;
      state = state.copyWith(isMutating: false);
      _invalidateRelated(driverId);
      await load();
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
          errorMessage: 'Failed to update driver assignment.',
        );
      }
      return 'Failed to update driver assignment.';
    }
  }

  Future<String?> removeAssignment() async {
    if (state.isMutating) return 'Another operation is in progress.';
    final previousDriverId = state.currentAssignment?.driverId;
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      final repo = ref.read(driverRepositoryProvider);
      await repo.removeDriver(vehicleId);
      if (!ref.mounted) return null;
      state = state.copyWith(isMutating: false);
      if (previousDriverId != null) {
        _invalidateRelated(previousDriverId);
      }
      await load();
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
          errorMessage: 'Failed to remove driver assignment.',
        );
      }
      return 'Failed to remove driver assignment.';
    }
  }

  void _invalidateRelated(int driverId) {
    ref.invalidate(dashboardSummaryProvider);
    ref.invalidate(vehicleDetailProvider(vehicleId));
    ref.invalidate(vehicleListProvider);
    ref.invalidate(driverDetailProvider(driverId));
    ref.invalidate(driverVehiclesProvider(driverId));
    ref.invalidate(driverListProvider);
  }
}
