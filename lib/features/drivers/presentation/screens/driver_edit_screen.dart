import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stark_vms_frontend/core/router/route_names.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/error_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/page_header.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/driver_providers.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/widgets/driver_form.dart';

class DriverEditScreen extends ConsumerStatefulWidget {
  final int driverId;

  const DriverEditScreen({super.key, required this.driverId});

  @override
  ConsumerState<DriverEditScreen> createState() => _DriverEditScreenState();
}

class _DriverEditScreenState extends ConsumerState<DriverEditScreen> {
  Future<void> _submit(DriverFormData data) async {
    final error = await ref
        .read(driverFormNotifierProvider.notifier)
        .updateDriver(
          id: widget.driverId,
          fullName: data.fullName,
          phoneNumber: data.phoneNumber,
          email: data.email,
          licenceNumber: data.licenceNumber,
          licenceExpiryDate: data.licenceExpiryDate,
          address: data.address,
          status: data.status,
        );
    if (!mounted) return;
    if (error == null) {
      AppToast.showSuccess(context, 'Driver updated successfully!');
      context.go(AppRoutes.driverDetailPath(widget.driverId));
    } else {
      AppToast.showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final driverAsync = ref.watch(driverDetailProvider(widget.driverId));
    final formState = ref.watch(driverFormNotifierProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Edit Driver',
                subtitle: 'Update driver contact and licence information.',
                breadcrumbs: [
                  BreadcrumbItem(
                    label: 'Drivers',
                    onTap: () => context.go(AppRoutes.drivers),
                  ),
                  BreadcrumbItem(
                    label: driverAsync.asData?.value.fullName ?? 'Driver #${widget.driverId}',
                    onTap: () =>
                        context.go(AppRoutes.driverDetailPath(widget.driverId)),
                  ),
                  const BreadcrumbItem(label: 'Edit'),
                ],
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Back to driver',
                  onPressed: () =>
                      context.go(AppRoutes.driverDetailPath(widget.driverId)),
                ),
              ),
              driverAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                ),
                error: (err, _) => ErrorStateView(
                  title: 'Failed to load driver',
                  message: err.toString(),
                  onRetry: () =>
                      ref.invalidate(driverDetailProvider(widget.driverId)),
                ),
                data: (driver) => DriverForm(
                  initialDriver: driver,
                  isSaving: formState.isSaving,
                  errorMessage: formState.errorMessage,
                  onSubmit: _submit,
                  onCancel: () =>
                      context.go(AppRoutes.driverDetailPath(widget.driverId)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
