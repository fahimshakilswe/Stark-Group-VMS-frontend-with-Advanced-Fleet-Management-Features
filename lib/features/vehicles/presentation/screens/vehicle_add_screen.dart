import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stark_vms_frontend/core/router/route_names.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/page_header.dart';
import 'package:stark_vms_frontend/features/documents/presentation/providers/registration_documents_provider.dart';
import 'package:stark_vms_frontend/features/documents/presentation/widgets/registration_documents_section.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/providers/vehicle_providers.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/widgets/vehicle_form.dart';

class VehicleAddScreen extends ConsumerStatefulWidget {
  const VehicleAddScreen({super.key});

  @override
  ConsumerState<VehicleAddScreen> createState() => _VehicleAddScreenState();
}

class _VehicleAddScreenState extends ConsumerState<VehicleAddScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(vehicleFormNotifierProvider.notifier).reset();
      ref.read(registrationDocumentsProvider.notifier).clear();
    });
  }

  Future<void> _handleSubmit(VehicleFormData data) async {
    // Prevent duplicate submissions while vehicle creation or upload runs.
    if (ref.read(vehicleFormNotifierProvider).isSaving ||
        ref.read(registrationDocumentsProvider).isUploading) {
      return;
    }

    final success = await ref
        .read(vehicleFormNotifierProvider.notifier)
        .createVehicle(
          vehicleNumber: data.vehicleNumber,
          vehicleType: data.vehicleType,
          brand: data.brand,
          model: data.model,
          manufacturingYear: data.manufacturingYear,
          color: data.color,
          fuelType: data.fuelType,
          seatingCapacity: data.seatingCapacity,
          driverName: data.driverName,
          driverPhone: data.driverPhone,
          status: data.status,
        );

    if (!success || !mounted) return;

    final createdVehicle = ref.read(vehicleFormNotifierProvider).vehicle;
    final pendingHasDocs = ref.read(registrationDocumentsProvider).hasDocuments;
    DocumentUploadBatchResult? uploadResult;

    if (createdVehicle != null && pendingHasDocs) {
      uploadResult = await ref
          .read(registrationDocumentsProvider.notifier)
          .uploadAll(createdVehicle.id);
    }

    if (!mounted) return;

    if (uploadResult != null && uploadResult.hasFailures) {
      AppToast.showError(
        context,
        'Vehicle registered, but ${uploadResult.failed} of ${uploadResult.failed + uploadResult.uploaded} document(s) failed to upload. You can retry from Edit Vehicle.',
      );
    } else if (uploadResult != null && uploadResult.uploaded > 0) {
      AppToast.showSuccess(
        context,
        'Vehicle registered with ${uploadResult.uploaded} document(s) uploaded!',
      );
    } else {
      AppToast.showSuccess(context, 'Vehicle registered successfully!');
    }
    context.go(AppRoutes.vehicles);
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = ref.watch(
      vehicleFormNotifierProvider.select((s) => s.isSaving),
    );
    final errorMessage = ref.watch(
      vehicleFormNotifierProvider.select((s) => s.errorMessage),
    );
    final vehicleNumberError = ref.watch(
      vehicleFormNotifierProvider.select((s) => s.vehicleNumberError),
    );
    final isUploadingDocuments = ref.watch(
      registrationDocumentsProvider.select((s) => s.isUploading),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Register Vehicle',
                subtitle:
                    'Add a new vehicle record to the enterprise fleet inventory.',
                breadcrumbs: [
                  BreadcrumbItem(
                    label: 'Vehicles',
                    onTap: () => context.go(AppRoutes.vehicles),
                  ),
                  const BreadcrumbItem(label: 'Register Vehicle'),
                ],
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Back to vehicles',
                  onPressed: () => context.go(AppRoutes.vehicles),
                ),
              ),
              VehicleForm(
                isSaving: isSaving || isUploadingDocuments,
                errorMessage: errorMessage,
                vehicleNumberError: vehicleNumberError,
                onSubmit: _handleSubmit,
                onCancel: () => context.go(AppRoutes.vehicles),
              ),
              const SizedBox(height: 20),
              const RegistrationDocumentsSection(),
            ],
          ),
        ),
      ),
    );
  }
}
