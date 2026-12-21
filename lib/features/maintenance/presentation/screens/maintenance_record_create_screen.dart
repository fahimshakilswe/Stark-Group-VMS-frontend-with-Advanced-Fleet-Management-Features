import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stark_vms_frontend/core/router/route_names.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/page_header.dart';
import 'package:stark_vms_frontend/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:stark_vms_frontend/features/maintenance/presentation/widgets/maintenance_form.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/providers/vehicle_providers.dart';

class MaintenanceRecordCreateScreen extends ConsumerStatefulWidget {
  final int vehicleId;

  const MaintenanceRecordCreateScreen({super.key, required this.vehicleId});

  @override
  ConsumerState<MaintenanceRecordCreateScreen> createState() =>
      _MaintenanceRecordCreateScreenState();
}

class _MaintenanceRecordCreateScreenState
    extends ConsumerState<MaintenanceRecordCreateScreen> {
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
        .createRecord(
          serviceDate: data.serviceDate,
          maintenanceType: data.maintenanceType,
          cost: data.cost,
          workshop: data.workshop,
          description: data.description,
        );
    if (!mounted) return;
    if (error == null) {
      AppToast.showSuccess(context, 'Maintenance record added successfully.');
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
    final vehicleAsync = ref.watch(vehicleDetailProvider(widget.vehicleId));
    final vehicle = vehicleAsync.asData?.value;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Add Maintenance Record',
                subtitle: 'Log a new service or repair record for this vehicle.',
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
                  const BreadcrumbItem(label: 'Add Maintenance'),
                ],
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Back to vehicle details',
                  onPressed: () =>
                      context.go(AppRoutes.vehicleDetailPath(widget.vehicleId)),
                ),
              ),
              MaintenanceForm(
                vehicleNumber: vehicle?.vehicleNumber,
                isSaving: _saving,
                errorMessage: _error,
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
