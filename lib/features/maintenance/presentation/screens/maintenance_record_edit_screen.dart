import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stark_vms_frontend/core/router/route_names.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/error_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/page_header.dart';
import 'package:stark_vms_frontend/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:stark_vms_frontend/features/maintenance/presentation/widgets/maintenance_form.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/providers/vehicle_providers.dart';

class MaintenanceRecordEditScreen extends ConsumerStatefulWidget {
  final int vehicleId;
  final int maintenanceId;

  const MaintenanceRecordEditScreen({
    super.key,
    required this.vehicleId,
    required this.maintenanceId,
  });

  @override
  ConsumerState<MaintenanceRecordEditScreen> createState() =>
      _MaintenanceRecordEditScreenState();
}

class _MaintenanceRecordEditScreenState
    extends ConsumerState<MaintenanceRecordEditScreen> {
  bool _saving = false;
  String? _error;

  Future<void> _submit(MaintenanceFormData data) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await ref
        .read(maintenanceHistoryProvider(widget.vehicleId).notifier)
        .updateRecord(
          maintenanceId: widget.maintenanceId,
          serviceDate: data.serviceDate,
          maintenanceType: data.maintenanceType,
          cost: data.cost,
          workshop: data.workshop,
          description: data.description,
        );
    if (!mounted) return;
    if (error == null) {
      AppToast.showSuccess(context, 'Maintenance record updated successfully.');
      context.go(AppRoutes.vehicleDetailPath(widget.vehicleId));
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final recordAsync = ref.watch(
      maintenanceRecordDetailProvider((
        vehicleId: widget.vehicleId,
        maintenanceId: widget.maintenanceId,
      )),
    );
    final vehicleAsync = ref.watch(vehicleDetailProvider(widget.vehicleId));
    final vehicle = vehicleAsync.asData?.value;
    final record = recordAsync.asData?.value;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Edit Maintenance Record',
                subtitle: 'Update service details for this vehicle.',
                breadcrumbs: [
                  BreadcrumbItem(
                    label: 'Vehicles',
                    onTap: () => context.go(AppRoutes.vehicles),
                  ),
                  BreadcrumbItem(
                    label: vehicle?.vehicleNumber ?? 'Vehicle #${widget.vehicleId}',
                    onTap: () =>
                        context.go(AppRoutes.vehicleDetailPath(widget.vehicleId)),
                  ),
                  const BreadcrumbItem(label: 'Edit Maintenance'),
                ],
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Back to vehicle details',
                  onPressed: () =>
                      context.go(AppRoutes.vehicleDetailPath(widget.vehicleId)),
                ),
              ),
              if (recordAsync.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                )
              else if (recordAsync.hasError || record == null)
                ErrorStateView(
                  title: 'Failed to load maintenance record',
                  message: recordAsync.error?.toString() ??
                      'Maintenance record not found.',
                  onRetry: () => ref.invalidate(
                    maintenanceRecordDetailProvider((
                      vehicleId: widget.vehicleId,
                      maintenanceId: widget.maintenanceId,
                    )),
                  ),
                )
              else
                MaintenanceForm(
                  vehicleNumber: vehicle?.vehicleNumber,
                  initialServiceDate: record.serviceDate,
                  initialMaintenanceType: record.maintenanceType,
                  initialCost: record.cost,
                  initialWorkshop: record.workshop,
                  initialDescription: record.description,
                  isSaving: _saving,
                  errorMessage: _error,
                  isEdit: true,
                  onSubmit: _submit,
                  onCancel: () =>
                      context.go(AppRoutes.vehicleDetailPath(widget.vehicleId)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
