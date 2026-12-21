import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:stark_vms_frontend/core/router/route_names.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/error_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/page_header.dart';
import 'package:stark_vms_frontend/features/documents/presentation/widgets/vehicle_documents_section.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/widgets/vehicle_driver_assignment_section.dart';
import 'package:stark_vms_frontend/features/maintenance/presentation/widgets/maintenance_history_section.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/entities/vehicle_entity.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/enums/vehicle_enums.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/providers/vehicle_providers.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/widgets/vehicle_form.dart';

class VehicleEditScreen extends ConsumerStatefulWidget {
  final int vehicleId;

  const VehicleEditScreen({super.key, required this.vehicleId});

  @override
  ConsumerState<VehicleEditScreen> createState() => _VehicleEditScreenState();
}

class _VehicleEditScreenState extends ConsumerState<VehicleEditScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(vehicleFormNotifierProvider.notifier)
          .loadVehicle(widget.vehicleId);
    });
  }

  Future<void> _handleSubmit(VehicleFormData data) async {
    final success = await ref
        .read(vehicleFormNotifierProvider.notifier)
        .updateVehicle(
          id: widget.vehicleId,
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

    if (success && mounted) {
      AppToast.showSuccess(context, 'Vehicle updated successfully!');
      context.pop();
      //context.go(AppRoutes.vehicles);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Select only the fields this screen renders to prevent rebuilds caused
    // by unrelated VehicleFormState updates (e.g. _invalidateDashboard).
    final formState = ref.watch(vehicleFormNotifierProvider.select((s) => (
      isLoading: s.isLoading,
      isSaving: s.isSaving,
      errorMessage: s.errorMessage,
      vehicleNumberError: s.vehicleNumberError,
      vehicle: s.vehicle,
    )));
    final vehicle = formState.vehicle;
    final vehicleNumber = vehicle?.vehicleNumber;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: vehicleNumber != null
                    ? 'Edit Vehicle $vehicleNumber'
                    : 'Edit Vehicle',
                subtitle: 'Update fleet specifications and operational status.',
                breadcrumbs: [
                  BreadcrumbItem(
                    label: 'Vehicles',
                    onTap: () =>// context.go(AppRoutes.vehicles),
                    context.pop(),
                  ),
                  BreadcrumbItem(label: vehicleNumber ?? 'Edit Vehicle'),
                ],
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Back to vehicles',
                  onPressed: () => //context.go(AppRoutes.vehicles)
                  context.pop()
                  ,
                ),
              ),

              // Loading skeleton state (also covers initial frame before loadVehicle starts or stale ID)
              if (formState.isLoading ||
                  (vehicle == null && formState.errorMessage == null) ||
                  (vehicle != null && vehicle.id != widget.vehicleId))
                Skeletonizer(
                  enabled: true,
                  child: VehicleForm(
                    initialVehicle: VehicleEntity(
                      id: widget.vehicleId,
                      vehicleNumber: 'DHA-METRO-GA-11-1001',
                      vehicleType: VehicleType.CAR.name,
                      brand: 'Toyota',
                      model: 'Corolla Altis',
                      manufacturingYear: 2022,
                      color: 'Silver',
                      fuelType: FuelType.OCTANE.name,
                      seatingCapacity: 5,
                      driverName: 'Rahim Uddin',
                      driverPhone: '+8801711000001',
                      status: VehicleStatus.AVAILABLE.name,
                    ),
                    onSubmit: (_) {},
                    onCancel: () => //context.go(AppRoutes.vehicles),
                    context.pop(),
                  ),
                )
              // Error loading vehicle
              else if (formState.errorMessage != null && vehicle == null)
                ErrorStateView(
                  title: 'Failed to load vehicle details',
                  message: formState.errorMessage!,
                  onRetry: () => ref
                      .read(vehicleFormNotifierProvider.notifier)
                      .loadVehicle(widget.vehicleId),
                )
              // Prepopulated form + full management sections for edit page
              else if (vehicle != null) ...[
                VehicleForm(
                  initialVehicle: vehicle,
                  isSaving: formState.isSaving,
                  errorMessage: formState.errorMessage,
                  vehicleNumberError: formState.vehicleNumberError,
                  onSubmit: _handleSubmit,
                  onCancel: () => //context.go(AppRoutes.vehicles),
                  context.pop(),
                ),
                const SizedBox(height: 20),
                VehicleDriverAssignmentSection(
                  vehicleId: vehicle.id,
                  vehicleStatus: vehicle.status,
                ),
                const SizedBox(height: 20),
                VehicleDocumentsSection(vehicleId: vehicle.id),
                const SizedBox(height: 20),
                MaintenanceHistorySection(
                  vehicleId: vehicle.id,
                  vehicleNumber: vehicle.vehicleNumber,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
