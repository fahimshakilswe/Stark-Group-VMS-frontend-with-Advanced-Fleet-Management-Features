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
import 'package:stark_vms_frontend/core/widgets/empty_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/error_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/page_header.dart';
import 'package:stark_vms_frontend/features/drivers/domain/entities/driver_entity.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/driver_providers.dart';

class DriverDetailScreen extends ConsumerWidget {
  final int driverId;

  const DriverDetailScreen({super.key, required this.driverId});

  Future<void> _handleDelete(
      BuildContext context, WidgetRef ref, DriverEntity driver) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Driver',
      message:
          'Delete driver ${driver.fullName}? Drivers with assignment history cannot be deleted - deactivate them instead.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed != true) return;
    final error = await ref
        .read(driverFormNotifierProvider.notifier)
        .deleteDriver(driver.id);
    if (!context.mounted) return;
    if (error == null) {
      AppToast.showSuccess(context, 'Driver deleted successfully.');
      context.go(AppRoutes.drivers);
    } else {
      AppToast.showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driverAsync = ref.watch(driverDetailProvider(driverId));
    final vehiclesAsync = ref.watch(driverVehiclesProvider(driverId));

    return driverAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
      error: (err, _) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ErrorStateView(
          title: 'Failed to load driver details',
          message: err.toString(),
          onRetry: () => ref.invalidate(driverDetailProvider(driverId)),
        ),
      ),
      data: (driver) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageHeader(
                  title: driver.fullName,
                  subtitle: driver.email,
                  breadcrumbs: [
                    BreadcrumbItem(
                      label: 'Drivers',
                      onTap: () => context.go(AppRoutes.drivers),
                    ),
                    BreadcrumbItem(label: driver.fullName),
                  ],
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Back to drivers',
                    onPressed: () => context.go(AppRoutes.drivers),
                  ),
                  actions: [
                    AppButton(
                      label: 'Edit Driver',
                      variant: AppButtonVariant.outline,
                      icon: Icons.edit_outlined,
                      onPressed: () =>
                          context.go(AppRoutes.editDriverPath(driver.id)),
                    ),
                    AppButton(
                      label: 'Delete',
                      variant: AppButtonVariant.destructive,
                      icon: Icons.delete_outline_rounded,
                      onPressed: () => _handleDelete(context, ref, driver),
                    ),
                  ],
                ),

                // Driver info card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Driver Information',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepBlue,
                            ),
                          ),
                          const Spacer(),
                          AppBadge.fromDriverStatus(driver.status),
                          if (driver.licenceExpired) ...[
                            const SizedBox(width: 8),
                            const AppBadge(
                              label: 'Licence Expired',
                              variant: BadgeVariant.destructive,
                              showDot: true,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1),
                      const SizedBox(height: 16),
                      _infoRow('Full Name', driver.fullName),
                      _infoRow('Phone Number', driver.phoneNumber),
                      _infoRow('Email', driver.email),
                      _infoRow('Driving Licence Number', driver.licenceNumber),
                      _infoRow(
                        'Licence Expiry Date',
                        Formatters.formatDisplayDate(driver.licenceExpiryDate),
                      ),
                      _infoRow(
                        'Address',
                        driver.address?.trim().isNotEmpty == true
                            ? driver.address!
                            : '—',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Assigned vehicles
                Container(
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
                        'Assigned Vehicles',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepBlue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Vehicles currently assigned to this driver.',
                        style: TextStyle(
                            fontSize: 13, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      vehiclesAsync.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                              child:
                                  CircularProgressIndicator(strokeWidth: 2.5)),
                        ),
                        error: (err, _) => ErrorStateView(
                          title: 'Failed to load assigned vehicles',
                          message: err.toString(),
                          onRetry: () =>
                              ref.invalidate(driverVehiclesProvider(driverId)),
                        ),
                        data: (vehicles) {
                          if (vehicles.isEmpty) {
                            return const EmptyStateView(
                              icon: Icons.directions_car_outlined,
                              title: 'No assigned vehicles',
                              description:
                                  'This driver is not currently assigned to any vehicle.',
                            );
                          }
                          return Column(
                            children: vehicles
                                .map(
                                  (v) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(
                                      Icons.directions_car_filled_outlined,
                                      color: AppColors.corporateBlue,
                                    ),
                                    title: Text(
                                      v.vehicleNumber,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.deepBlue,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${v.brand} ${v.model} • ${v.vehicleType}',
                                    ),
                                    trailing: AppBadge.fromStatus(v.status),
                                    onTap: () => context
                                        .go(AppRoutes.vehicleDetailPath(v.id)),
                                  ),
                                )
                                .toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 190,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: AppColors.charcoal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
