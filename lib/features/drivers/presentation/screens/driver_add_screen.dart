import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stark_vms_frontend/core/router/route_names.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/page_header.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/driver_providers.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/widgets/driver_form.dart';

class DriverAddScreen extends ConsumerStatefulWidget {
  const DriverAddScreen({super.key});

  @override
  ConsumerState<DriverAddScreen> createState() => _DriverAddScreenState();
}

class _DriverAddScreenState extends ConsumerState<DriverAddScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(driverFormNotifierProvider.notifier).reset();
    });
  }

  Future<void> _submit(DriverFormData data) async {
    final error = await ref.read(driverFormNotifierProvider.notifier).createDriver(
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
      AppToast.showSuccess(context, 'Driver created successfully!');
      context.go(AppRoutes.drivers);
    } else {
      AppToast.showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                title: 'Add Driver',
                subtitle: 'Register a new driver in the fleet system.',
                breadcrumbs: [
                  BreadcrumbItem(
                    label: 'Drivers',
                    onTap: () => context.go(AppRoutes.drivers),
                  ),
                  const BreadcrumbItem(label: 'Add Driver'),
                ],
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Back to drivers',
                  onPressed: () => context.go(AppRoutes.drivers),
                ),
              ),
              DriverForm(
                isSaving: formState.isSaving,
                errorMessage: formState.errorMessage,
                onSubmit: _submit,
                onCancel: () => context.go(AppRoutes.drivers),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
