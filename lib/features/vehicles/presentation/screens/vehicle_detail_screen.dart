import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stark_vms_frontend/core/router/route_names.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/utils/formatters.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/app_badge.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/core/widgets/confirm_dialog.dart';
import 'package:stark_vms_frontend/core/widgets/error_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/page_header.dart';
import 'package:stark_vms_frontend/features/documents/presentation/widgets/vehicle_documents_section.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/vehicle_assignment_provider.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/widgets/vehicle_driver_assignment_summary.dart';
import 'package:stark_vms_frontend/features/maintenance/presentation/widgets/maintenance_history_section.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/entities/vehicle_entity.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/enums/vehicle_enums.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/providers/vehicle_providers.dart';

class VehicleDetailScreen extends ConsumerWidget {
  final int vehicleId;

  const VehicleDetailScreen({super.key, required this.vehicleId});

  Future<void> _handleDelete(
    BuildContext context,
    WidgetRef ref,
    VehicleEntity vehicle,
  ) async {
    final result = await ConfirmDialog.showDeleteVehicle(
      context,
      vehicleNumber: vehicle.vehicleNumber,
      onConfirmDelete: () =>
          ref.read(vehicleFormNotifierProvider.notifier).deleteVehicle(vehicle.id),
    );
    if (!context.mounted || result == null) return;
    if (result == true) {
      AppToast.showSuccess(
        context,
        'Vehicle ${vehicle.vehicleNumber} deleted successfully.',
      );
      context.go(AppRoutes.vehicles);
    } else {
      final error = ref.read(vehicleFormNotifierProvider).errorMessage;
      if (error != null && error.isNotEmpty) {
        AppToast.showError(context, error);
      }
    }
  }

  Future<void> _changeStatus(
    BuildContext context,
    WidgetRef ref,
    VehicleEntity vehicle,
  ) async {
    final current = VehicleStatus.fromString(vehicle.status);
    final allowed = current?.allowedTransitions ?? const <VehicleStatus>[];
    if (allowed.isEmpty) return;
    final selected = await showDialog<VehicleStatus>(
      context: context,
      builder: (dialogContext) => _VehicleStatusDialog(
        currentStatus: current,
        allowedTransitions: allowed,
      ),
    );
    if (selected == null || !context.mounted) return;
    final updated = await ref
        .read(vehicleFormNotifierProvider.notifier)
        .updateVehicleStatus(vehicle.id, selected.apiValue);
    if (!context.mounted) return;
    if (updated != null) {
      ref.invalidate(vehicleAssignmentProvider(vehicle.id));
      AppToast.showSuccess(
        context,
        'Vehicle status updated to ${selected.displayName}.',
      );
    } else {
      final error = ref.read(vehicleFormNotifierProvider).errorMessage;
      AppToast.showError(context, error ?? 'Failed to update vehicle status.');
    }
  }

  void _goToEdit(BuildContext context, VehicleEntity vehicle) {
    context.push(AppRoutes.editVehiclePath(vehicle.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicleAsync = ref.watch(vehicleDetailProvider(vehicleId));
    final isUpdatingStatus = ref.watch(
      vehicleFormNotifierProvider.select((s) => s.isSaving),
    );

    return vehicleAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
      error: (err, _) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ErrorStateView(
          title: 'Failed to load vehicle details',
          message: err.toString(),
          onRetry: () => ref.invalidate(vehicleDetailProvider(vehicleId)),
        ),
      ),
      data: (vehicle) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1320),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageHeader(
                  title: vehicle.vehicleNumber,
                  subtitle: '${vehicle.brand} ${vehicle.model}',
                  breadcrumbs: [
                    const BreadcrumbItem(label: 'Stark Group VMS'),
                    BreadcrumbItem(
                      label: 'Vehicle Fleet',
                      onTap: () => context.go(AppRoutes.vehicles),
                    ),
                    BreadcrumbItem(label: vehicle.vehicleNumber),
                  ],
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Back to vehicles',
                    onPressed: () => context.go(AppRoutes.vehicles),
                  ),
                  actions: [
                    AppButton(
                      label: 'Edit Vehicle',
                      variant: AppButtonVariant.outline,
                      icon: Icons.edit_outlined,
                      onPressed: () => _goToEdit(context, vehicle),
                    ),
                    AppButton(
                      label: 'Delete',
                      variant: AppButtonVariant.destructive,
                      icon: Icons.delete_outline_rounded,
                      onPressed: () => _handleDelete(context, ref, vehicle),
                    ),
                  ],
                ),

                // Vehicle info & status management
                _VehicleInfoCard(
                  vehicle: vehicle,
                  isUpdatingStatus: isUpdatingStatus,
                  onChangeStatus: () => _changeStatus(context, ref, vehicle),
                ),
                const SizedBox(height: 20),

                // Read-only overviews; full management lives on the edit page
                VehicleDriverAssignmentSummary(
                  vehicleId: vehicle.id,
                  onEditVehicle: () => _goToEdit(context, vehicle),
                ),
                const SizedBox(height: 20),

                VehicleDocumentsSection(
                  vehicleId: vehicle.id,
                  manageable: false,
                  onEditVehicle: () => _goToEdit(context, vehicle),
                ),
                const SizedBox(height: 20),

                MaintenanceHistorySection(
                  vehicleId: vehicle.id,
                  vehicleNumber: vehicle.vehicleNumber,
                  manageable: false,
                  onEditVehicle: () => _goToEdit(context, vehicle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VehicleInfoCard extends StatelessWidget {
  final VehicleEntity vehicle;
  final bool isUpdatingStatus;
  final VoidCallback onChangeStatus;

  const _VehicleInfoCard({
    required this.vehicle,
    required this.isUpdatingStatus,
    required this.onChangeStatus,
  });

  @override
  Widget build(BuildContext context) {
    final parsedStatus = VehicleStatus.fromString(vehicle.status);
    final transitions =
        parsedStatus?.allowedTransitions ?? const <VehicleStatus>[];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Vehicle Overview',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepBlue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  AppBadge.fromStatus(vehicle.status),
                ],
              ),
              AppButton(
                label: transitions.isEmpty
                    ? 'No Status Transitions'
                    : 'Change Status',
                icon: Icons.swap_vert_rounded,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.sm,
                isLoading: isUpdatingStatus,
                onPressed: (isUpdatingStatus || transitions.isEmpty)
                    ? null
                    : onChangeStatus,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 960
                  ? 4
                  : constraints.maxWidth >= 620
                      ? 3
                      : 2;
              final items = [
                ('Vehicle Type', VehicleType.fromString(vehicle.vehicleType)?.displayName ?? vehicle.vehicleType),
                ('Brand', vehicle.brand),
                ('Model', vehicle.model),
                ('Manufacturing Year', vehicle.manufacturingYear?.toString() ?? '—'),
                ('Color', vehicle.color?.trim().isNotEmpty == true ? vehicle.color! : '—'),
                ('Fuel Type', FuelType.fromString(vehicle.fuelType)?.displayName ?? vehicle.fuelType),
                ('Seating Capacity', vehicle.seatingCapacity != null ? '${vehicle.seatingCapacity} seats' : '—'),
                ('Driver Name', vehicle.driverName?.trim().isNotEmpty == true ? vehicle.driverName! : 'Unassigned'),
                ('Driver Phone', vehicle.driverPhone?.trim().isNotEmpty == true ? vehicle.driverPhone! : '—'),
                ('Created At', Formatters.formatDisplayDateTime(vehicle.createdAt?.toIso8601String())),
              ];

              final rows = <Widget>[];
              for (int i = 0; i < items.length; i += cols) {
                final slice = items.sublist(
                  i,
                  i + cols > items.length ? items.length : i + cols,
                );
                rows.add(
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(cols, (j) {
                        if (j >= slice.length) {
                          return const Expanded(child: SizedBox.shrink());
                        }
                        final item = slice[j];
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.$1,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.$2,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.charcoal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              );
            },
          ),
          if (parsedStatus != null && transitions.isNotEmpty) ...[
            const SizedBox(height: 6),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 12),
            Text(
              'Allowed status transitions from ${parsedStatus.displayName}: ${transitions.map((t) => t.displayName).join(', ')}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VehicleStatusDialog extends StatefulWidget {
  final VehicleStatus? currentStatus;
  final List<VehicleStatus> allowedTransitions;

  const _VehicleStatusDialog({
    required this.currentStatus,
    required this.allowedTransitions,
  });

  @override
  State<_VehicleStatusDialog> createState() => _VehicleStatusDialogState();
}

class _VehicleStatusDialogState extends State<_VehicleStatusDialog> {
  late VehicleStatus _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.allowedTransitions.first;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Change Vehicle Status',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepBlue,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Current status: ${widget.currentStatus?.displayName ?? 'Unknown'}',
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ...widget.allowedTransitions.map(
                (status) => InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _selected = status),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _selected == status
                          ? AppColors.infoBackground
                          : AppColors.softGray,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _selected == status
                            ? AppColors.corporateBlue
                            : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _selected == status
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 18,
                          color: _selected == status
                              ? AppColors.corporateBlue
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          status.displayName,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: _selected == status
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: AppColors.charcoal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (_selected == VehicleStatus.INACTIVE ||
                  _selected == VehicleStatus.MAINTENANCE)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Setting the vehicle to Inactive or Maintenance will end any active driver assignment.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFFB45309),
                    ),
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: 'Cancel',
                    variant: AppButtonVariant.outline,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  AppButton(
                    label: 'Update Status',
                    onPressed: () => Navigator.of(context).pop(_selected),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
