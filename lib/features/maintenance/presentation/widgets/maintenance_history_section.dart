import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/utils/formatters.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/core/widgets/confirm_dialog.dart';
import 'package:stark_vms_frontend/core/widgets/empty_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/error_state_view.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/entities/maintenance_record_entity.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/enums/maintenance_type.dart';
import 'package:stark_vms_frontend/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:stark_vms_frontend/features/maintenance/presentation/widgets/maintenance_form.dart';
import 'package:stark_vms_frontend/features/mock_data/mock_seed_trigger.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/widgets/vehicle_pagination_bar.dart';

/// Section showing documents, expiry summaries and document actions.
///
/// On the vehicle details screen it runs in read-only mode (`manageable: false`)
/// showing details/downloads plus an Edit Vehicle shortcut; on the edit vehicle
/// screen full add/edit/delete management is available.
class MaintenanceHistorySection extends ConsumerWidget {
  final int vehicleId;
  final String? vehicleNumber;
  final bool manageable;
  final VoidCallback? onEditVehicle;

  const MaintenanceHistorySection({
    super.key,
    required this.vehicleId,
    this.vehicleNumber,
    this.manageable = true,
    this.onEditVehicle,
  });

  Future<void> _openCreateDialog(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(maintenanceHistoryProvider(vehicleId).notifier);
    final created = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _MaintenanceFormDialog(
        title: 'Add Maintenance Record',
        vehicleNumber: vehicleNumber,
        onSubmit: (data) => notifier.createRecord(
          serviceDate: data.serviceDate,
          maintenanceType: data.maintenanceType,
          cost: data.cost,
          workshop: data.workshop,
          description: data.description,
        ),
      ),
    );
    if (created == true && context.mounted) {
      AppToast.showSuccess(context, 'Maintenance record added successfully.');
    }
  }

  Future<void> _openEditDialog(
    BuildContext context,
    WidgetRef ref,
    MaintenanceRecordEntity record,
  ) async {
    final notifier = ref.read(maintenanceHistoryProvider(vehicleId).notifier);
    final updated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _MaintenanceFormDialog(
        title: 'Edit Maintenance Record',
        vehicleNumber: vehicleNumber,
        initialRecord: record,
        onSubmit: (data) => notifier.updateRecord(
          maintenanceId: record.id,
          serviceDate: data.serviceDate,
          maintenanceType: data.maintenanceType,
          cost: data.cost,
          workshop: data.workshop,
          description: data.description,
        ),
      ),
    );
    if (updated == true && context.mounted) {
      AppToast.showSuccess(context, 'Maintenance record updated successfully.');
    }
  }

  Future<void> _pickDateRange(
    BuildContext context,
    WidgetRef ref,
    MaintenanceHistoryState state,
  ) async {
    final notifier = ref.read(maintenanceHistoryProvider(vehicleId).notifier);
    final now = DateTime.now();
    final initialStart =
        Formatters.tryParseDate(state.fromDateFilter) ?? now.subtract(const Duration(days: 365));
    final initialEnd = Formatters.tryParseDate(state.toDateFilter) ?? now;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1990),
      lastDate: now.isAfter(initialEnd) ? now : initialEnd,
      initialDateRange: DateTimeRange(
        start: initialStart.isAfter(initialEnd) ? initialEnd : initialStart,
        end: initialEnd,
      ),
    );
    if (picked == null) return;
    notifier.setDateRange(
      Formatters.formatApiDate(picked.start),
      Formatters.formatApiDate(picked.end),
    );
  }

  Future<void> _handleDelete(
    BuildContext context,
    WidgetRef ref,
    MaintenanceRecordEntity record,
  ) async {
    final notifier = ref.read(maintenanceHistoryProvider(vehicleId).notifier);
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Maintenance Record',
      message:
          'Delete the ${MaintenanceType.fromString(record.maintenanceType)?.displayName ?? record.maintenanceType} record on ${Formatters.formatDisplayDate(record.serviceDate)}?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed != true) return;
    final error = await notifier.deleteRecord(record.id);
    if (!context.mounted) return;
    if (error == null) {
      AppToast.showSuccess(context, 'Maintenance record deleted successfully.');
    } else {
      AppToast.showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(maintenanceHistoryProvider(vehicleId));
    final notifier = ref.read(maintenanceHistoryProvider(vehicleId).notifier);
    final history = state.history;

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
          MockSeedTrigger(
            onSeed: (seeder) =>
                seeder.ensureMockMaintenanceForVehicle(vehicleId),
            onSeeded: notifier.refresh,
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Maintenance History',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepBlue,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Service records, workshops and maintenance costs for this vehicle',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    label: 'Refresh',
                    variant: AppButtonVariant.outline,
                    size: AppButtonSize.sm,
                    icon: Icons.refresh_rounded,
                    isLoading: state.isLoading && state.hasLoadedOnce,
                    onPressed: notifier.refresh,
                  ),
                  const SizedBox(width: 8),
                  if (manageable)
                    AppButton(
                      label: 'Add Record',
                      icon: Icons.add_rounded,
                      size: AppButtonSize.sm,
                      onPressed: () => _openCreateDialog(context, ref),
                    )
                  else if (onEditVehicle != null)
                    AppButton(
                      label: 'Edit Vehicle',
                      icon: Icons.edit_outlined,
                      size: AppButtonSize.sm,
                      onPressed: onEditVehicle,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (history != null && history.totalRecords > 0) ...[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _statChip('Total Records', '${history.totalRecords}',
                    AppColors.deepBlue, AppColors.infoBackground),
                _statChip('Total Cost',
                    Formatters.formatCurrency(history.totalCost),
                    AppColors.green, AppColors.successBackground),
                _statChip('Average Cost',
                    Formatters.formatCurrency(history.averageCost),
                    AppColors.charcoal, AppColors.surfaceSecondary),
                if (history.earliestServiceDate != null)
                  _statChip(
                    'Period',
                    '${Formatters.formatDisplayDate(history.earliestServiceDate)} – ${Formatters.formatDisplayDate(history.latestServiceDate)}',
                    AppColors.textSecondary,
                    AppColors.softGray,
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],

          // Filters (type + date range)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: state.maintenanceTypeFilter ?? 'ALL',
                    items: [
                      const DropdownMenuItem(
                          value: 'ALL', child: Text('All Types')),
                      ...MaintenanceType.values.map(
                        (t) => DropdownMenuItem(
                          value: t.name,
                          child: Text(t.displayName),
                        ),
                      ),
                    ],
                    onChanged: (v) =>
                        notifier.setMaintenanceTypeFilter(v == 'ALL' ? null : v),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.charcoal,
                    ),
                  ),
                ),
              ),
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: '${state.sortBy}:${state.sortDir}',
                    items: const [
                      DropdownMenuItem(
                        value: 'serviceDate:desc',
                        child: Text('Newest First'),
                      ),
                      DropdownMenuItem(
                        value: 'serviceDate:asc',
                        child: Text('Oldest First'),
                      ),
                      DropdownMenuItem(
                        value: 'cost:desc',
                        child: Text('Highest Cost'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      final parts = v.split(':');
                      notifier.setSort(parts[0], parts[1]);
                    },
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.charcoal,
                    ),
                  ),
                ),
              ),
              if (state.fromDateFilter != null || state.toDateFilter != null)
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.infoBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.infoBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.date_range_outlined,
                          size: 15, color: AppColors.deepBlue),
                      const SizedBox(width: 6),
                      Text(
                        '${Formatters.formatDisplayDate(state.fromDateFilter)} – ${Formatters.formatDisplayDate(state.toDateFilter)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepBlue,
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => notifier.setDateRange(null, null),
                        child: const Icon(Icons.close_rounded,
                            size: 15, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                )
              else
                TextButton.icon(
                  onPressed: () => _pickDateRange(context, ref, state),
                  icon: const Icon(Icons.date_range_outlined, size: 16),
                  label: const Text('Date Range'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.charcoal,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                  ),
                ),
              if (state.hasActiveFilters)
                TextButton.icon(
                  onPressed: notifier.resetFilters,
                  icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                  label: const Text('Clear'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.red),
                ),
            ],
          ),
          const SizedBox(height: 14),

          if (state.isInitialLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
            )
          else if (state.errorMessage != null && state.records.isEmpty)
            ErrorStateView(
              title: 'Failed to load maintenance history',
              message: state.errorMessage!,
              onRetry: notifier.refresh,
            )
          else if (state.hasLoadedOnce && state.records.isEmpty)
            EmptyStateView(
              icon: Icons.build_outlined,
              title: 'No maintenance history',
              description: state.hasActiveFilters
                  ? 'No maintenance records match the selected filters.'
                  : 'No maintenance records have been logged for this vehicle yet.',
              actionLabel: state.hasActiveFilters ? 'Clear Filters' : null,
              onAction: state.hasActiveFilters ? notifier.resetFilters : null,
            )
          else ...[
            if (state.isLoading)
              const LinearProgressIndicator(
                minHeight: 3,
                backgroundColor: AppColors.surfaceSecondary,
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.corporateBlue),
              ),
            ...state.records.map(
              (record) => _MaintenanceRecordCard(
                record: record,
                isBusy: state.isMutating,
                onDetails: () => showMaintenanceDetailsDialog(
                  context,
                  record: record,
                ),
                onEdit: manageable ? () => _openEditDialog(context, ref, record) : null,
                onDelete: manageable ? () => _handleDelete(context, ref, record) : null,
              ),
            ),
            if (state.totalPages > 1 || state.totalElements > state.pageSize)
              VehiclePaginationBar(
                startItem: state.startItem,
                endItem: state.endItem,
                totalElements: state.totalElements,
                displayPage: state.displayPage,
                displayTotalPages: state.displayTotalPages,
                canGoPrevious: state.canGoPrevious,
                canGoNext: state.canGoNext,
                isLoading: state.isLoading,
                onPrevious: notifier.previousPage,
                onNext: notifier.nextPage,
                itemUnitSingular: 'record',
              ),
          ],
        ],
      ),
    );
  }

  Widget _statChip(String label, String value, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _MaintenanceRecordCard extends StatelessWidget {
  final MaintenanceRecordEntity record;
  final bool isBusy;
  final VoidCallback onDetails;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _MaintenanceRecordCard({
    required this.record,
    required this.isBusy,
    required this.onDetails,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final typeLabel =
        MaintenanceType.fromString(record.maintenanceType)?.displayName ??
            record.maintenanceType;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.warningBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.warningBorder),
                ),
                child: const Icon(Icons.build_outlined,
                    size: 19, color: Color(0xFFB45309)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      typeLabel,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Formatters.formatDisplayDate(record.serviceDate),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (record.workshop != null &&
                        record.workshop!.trim().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.store_outlined,
                              size: 13, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              record.workshop!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                Formatters.formatCurrency(record.cost),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepBlue,
                ),
              ),
            ],
          ),
          if (record.description != null &&
              record.description!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              record.description!,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.35,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: isBusy ? null : onDetails,
                icon: const Icon(Icons.info_outline_rounded, size: 15),
                label: const Text('Details'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.deepBlue,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
              ),
              if (onEdit != null)
                TextButton.icon(
                  onPressed: isBusy ? null : onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.corporateBlue,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                ),
              if (onDelete != null)
                TextButton.icon(
                  onPressed: isBusy ? null : onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 15),
                  label: const Text('Delete'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.red,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MaintenanceFormDialog extends ConsumerStatefulWidget {
  final String title;
  final String? vehicleNumber;
  final MaintenanceRecordEntity? initialRecord;
  final Future<String?> Function(MaintenanceFormData data) onSubmit;

  const _MaintenanceFormDialog({
    required this.title,
    this.vehicleNumber,
    this.initialRecord,
    required this.onSubmit,
  });

  @override
  ConsumerState<_MaintenanceFormDialog> createState() =>
      _MaintenanceFormDialogState();
}

class _MaintenanceFormDialogState extends ConsumerState<_MaintenanceFormDialog> {
  bool _saving = false;
  String? _error;

  Future<void> _submit(MaintenanceFormData data) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSubmit(data);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final record = widget.initialRecord;
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepBlue,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed:
                        _saving ? null : () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              MaintenanceForm(
                vehicleNumber: widget.vehicleNumber,
                initialServiceDate: record?.serviceDate,
                initialMaintenanceType: record?.maintenanceType,
                initialCost: record?.cost,
                initialWorkshop: record?.workshop,
                initialDescription: record?.description,
                isSaving: _saving,
                errorMessage: _error,
                isEdit: record != null,
                onSubmit: _submit,
                onCancel: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Displays full details for a maintenance record.
Future<void> showMaintenanceDetailsDialog(
  BuildContext context, {
  required MaintenanceRecordEntity record,
}) {
  final typeLabel =
      MaintenanceType.fromString(record.maintenanceType)?.displayName ??
          record.maintenanceType;

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Maintenance Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepBlue,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _row('Vehicle', record.vehicleNumber ?? 'Vehicle #${record.vehicleId}'),
              _row('Maintenance Type', typeLabel),
              _row('Service Date', Formatters.formatDisplayDate(record.serviceDate)),
              _row('Cost', Formatters.formatCurrency(record.cost)),
              _row(
                'Workshop / Vendor',
                record.workshop?.trim().isNotEmpty == true
                    ? record.workshop!
                    : '—',
              ),
              _row(
                'Notes',
                record.description?.trim().isNotEmpty == true
                    ? record.description!
                    : '—',
              ),
              _row('Created At', Formatters.formatDisplayDateTime(record.createdAt)),
              if (record.updatedAt != null)
                _row('Updated At',
                    Formatters.formatDisplayDateTime(record.updatedAt)),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: AppButton(
                  label: 'Close',
                  variant: AppButtonVariant.outline,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _row(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.charcoal,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}
