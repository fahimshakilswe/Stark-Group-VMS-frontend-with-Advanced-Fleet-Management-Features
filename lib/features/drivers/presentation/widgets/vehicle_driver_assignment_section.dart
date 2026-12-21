import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/utils/formatters.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/core/widgets/confirm_dialog.dart';
import 'package:stark_vms_frontend/features/drivers/domain/entities/driver_entity.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/vehicle_assignment_provider.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/enums/vehicle_enums.dart';

/// Driver assignment panel displayed inside the edit vehicle screen.
class VehicleDriverAssignmentSection extends ConsumerWidget {
  final int vehicleId;
  final String vehicleStatus;

  const VehicleDriverAssignmentSection({
    super.key,
    required this.vehicleId,
    required this.vehicleStatus,
  });

  bool get _vehicleEligible {
    final status = VehicleStatus.fromString(vehicleStatus);
    return status != VehicleStatus.INACTIVE &&
        status != VehicleStatus.MAINTENANCE;
  }

  Future<void> _openDriverPicker(
    BuildContext context,
    WidgetRef ref, {
    required bool isChange,
  }) async {
    final notifier = ref.read(vehicleAssignmentProvider(vehicleId).notifier);
    final currentDriverId =
        ref.read(vehicleAssignmentProvider(vehicleId)).currentAssignment?.driverId;
    final selected = await showDialog<DriverEntity>(
      context: context,
      builder: (_) => _DriverPickerDialog(
        loadDrivers: () async {
          try {
            await notifier.seedAssignableDriversIfEmpty();
          } catch (_) {}
          return notifier.loadAssignableDrivers();
        },
        excludeDriverId: currentDriverId,
      ),
    );
    if (selected == null || !context.mounted) return;

    final error = await notifier.assignOrChange(
      driverId: selected.id,
      isChange: isChange,
    );
    if (!context.mounted) return;
    if (error == null) {
      AppToast.showSuccess(
        context,
        isChange
            ? 'Driver changed to ${selected.fullName}.'
            : 'Driver ${selected.fullName} assigned successfully.',
      );
    } else {
      AppToast.showError(context, error);
    }
  }

  Future<void> _removeDriver(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(vehicleAssignmentProvider(vehicleId).notifier);
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Remove Assigned Driver',
      message:
          'Remove the currently assigned driver from this vehicle? The assignment history will be preserved.',
      confirmLabel: 'Remove',
      isDestructive: true,
    );
    if (confirmed != true) return;
    final error = await notifier.removeAssignment();
    if (!context.mounted) return;
    if (error == null) {
      AppToast.showSuccess(context, 'Driver assignment removed.');
    } else {
      AppToast.showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vehicleAssignmentProvider(vehicleId));
    final current = state.currentAssignment;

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
          const Text(
            'Driver Assignment',
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: AppColors.deepBlue,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Assign, change or remove the active driver for this vehicle.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),

          if (!_vehicleEligible) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warningBackground,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.warningBorder),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: Color(0xFFB45309), size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Inactive or maintenance vehicles cannot be assigned a driver. Set the vehicle status to Active or Available first.',
                      style: TextStyle(
                          fontSize: 12.5, color: Color(0xFF92400E)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          if (state.isLoading && !state.hasLoadedOnce)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
            )
          else if (state.errorMessage != null && current == null && !state.hasLoadedOnce)
            Text(
              state.errorMessage!,
              style: const TextStyle(color: AppColors.red, fontSize: 13),
            )
          else if (current != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.infoBackground,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.infoBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.corporateBlue,
                        child: Icon(Icons.person_rounded,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              current.driverName ?? 'Driver #${current.driverId}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepBlue,
                              ),
                            ),
                            if (current.driverPhone != null)
                              Text(
                                current.driverPhone!,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            if (current.licenceNumber != null)
                              Text(
                                'Licence: ${current.licenceNumber}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'monospace',
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.green, size: 20),
                    ],
                  ),
                  if (current.startDate != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Assigned since ${Formatters.formatDisplayDate(current.startDate)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.softGray,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  Icon(Icons.person_off_outlined,
                      color: AppColors.textSecondary, size: 20),
                  SizedBox(width: 10),
                  Text(
                    'No driver is currently assigned to this vehicle.',
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (_vehicleEligible && current == null)
                AppButton(
                  label: 'Assign Driver',
                  icon: Icons.person_add_alt_1_rounded,
                  size: AppButtonSize.sm,
                  isLoading: state.isMutating,
                  onPressed: state.isMutating
                      ? null
                      : () => _openDriverPicker(context, ref, isChange: false),
                ),
              if (_vehicleEligible && current != null) ...[
                AppButton(
                  label: 'Change Driver',
                  icon: Icons.swap_horiz_rounded,
                  variant: AppButtonVariant.outline,
                  size: AppButtonSize.sm,
                  onPressed: state.isMutating
                      ? null
                      : () => _openDriverPicker(context, ref, isChange: true),
                ),
                AppButton(
                  label: 'Remove Driver',
                  icon: Icons.person_remove_outlined,
                  variant: AppButtonVariant.destructive,
                  size: AppButtonSize.sm,
                  isLoading: state.isMutating,
                  onPressed: state.isMutating
                      ? null
                      : () => _removeDriver(context, ref),
                ),
              ],
            ],
          ),

          if (state.history.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Divider(height: 1),
            const SizedBox(height: 12),
            const Text(
              'Assignment History',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.deepBlue,
              ),
            ),
            const SizedBox(height: 8),
            ...state.history.map(
              (h) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      h.active
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 14,
                      color: h.active
                          ? AppColors.green
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${h.driverName ?? 'Driver #${h.driverId}'} • ${Formatters.formatDisplayDate(h.startDate)}'
                        '${h.endDate != null ? ' – ${Formatters.formatDisplayDate(h.endDate)}' : ' (current)'}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              h.active ? FontWeight.w600 : FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DriverPickerDialog extends StatefulWidget {
  final Future<List<DriverEntity>> Function() loadDrivers;
  final int? excludeDriverId;

  const _DriverPickerDialog({
    required this.loadDrivers,
    this.excludeDriverId,
  });

  @override
  State<_DriverPickerDialog> createState() => _DriverPickerDialogState();
}

class _DriverPickerDialogState extends State<_DriverPickerDialog> {
  List<DriverEntity>? _drivers;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final drivers = await widget.loadDrivers();
      if (!mounted) return;
      setState(() {
        _drivers = drivers
            .where((d) => d.id != widget.excludeDriverId)
            .toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final drivers = _drivers ?? const <DriverEntity>[];
    final filtered = drivers.where((d) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return d.fullName.toLowerCase().contains(q) ||
          d.phoneNumber.toLowerCase().contains(q) ||
          d.licenceNumber.toLowerCase().contains(q);
    }).toList();

    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select Available Driver',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepBlue,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Filter by name, phone or licence...',
                  prefixIcon: Icon(Icons.search_rounded, size: 18),
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 12),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Failed to load drivers: $_error',
                    style: const TextStyle(color: AppColors.red),
                  ),
                )
              else if (_drivers == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                )
              else if (filtered.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'No eligible active drivers available.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final d = filtered[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 2),
                        title: Text(
                          d.fullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                        subtitle: Text(
                          '${d.phoneNumber} • ${d.licenceNumber}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).pop(d),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 8),
              const Text(
                'Only active drivers with a valid (non-expired) licence can be assigned.',
                style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
