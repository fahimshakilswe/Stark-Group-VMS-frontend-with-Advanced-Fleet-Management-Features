import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:stark_vms_frontend/core/router/route_names.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/core/widgets/error_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/page_header.dart';
import 'package:stark_vms_frontend/features/dashboard/presentation/widgets/summary_metric_card.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/entities/dashboard_metrics_entity.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/enums/vehicle_enums.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/providers/vehicle_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _navigateToVehiclesWithFilter(
    BuildContext context,
    WidgetRef ref,
    String? status,
  ) {
    ref.read(vehicleListProvider.notifier).applyStatusFilter(status);
    context.go(AppRoutes.vehicles);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(dashboardMetricsProvider);
    final cachedMetrics = metricsAsync.asData?.value;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dashboard Header
              PageHeader(
                title: 'Fleet Dashboard',
                subtitle:
                    'Real-time overview of fleet statistics, vehicle operational statuses, and assignments.',
                breadcrumbs: const [
                  BreadcrumbItem(label: 'Stark Group VMS'),
                  BreadcrumbItem(label: 'Dashboard'),
                ],
                actions: [
                  AppButton(
                    label: 'Refresh',
                    variant: AppButtonVariant.outline,
                    icon: Icons.refresh_rounded,
                    isLoading:
                        metricsAsync.isLoading || metricsAsync.isRefreshing,
                    onPressed:
                        (metricsAsync.isLoading || metricsAsync.isRefreshing)
                            ? null
                            : () => ref.invalidate(dashboardMetricsProvider),
                  ),
                  AppButton(
                    label: 'Register Vehicle',
                    icon: Icons.add_rounded,
                    onPressed: () => context.go(AppRoutes.addVehicle),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Summary Metrics Cards Grid — keep cached data visible during refreshes
              if (cachedMetrics != null)
                _buildMetricsGrid(context, ref, cachedMetrics)
              else if (metricsAsync.isLoading)
                Skeletonizer(
                  enabled: true,
                  child: _buildMetricsGrid(
                    context,
                    ref,
                    const DashboardMetricsEntity(
                      totalVehicles: 20,
                      availableVehicles: 11,
                      activeVehicles: 6,
                      inactiveVehicles: 1,
                      underMaintenance: 2,
                    ),
                  ),
                )
              else if (metricsAsync.hasError)
                ErrorStateView(
                  title: 'Unable to load fleet summary metrics',
                  message: metricsAsync.error.toString(),
                  onRetry: () => ref.invalidate(dashboardMetricsProvider),
                ),

              const SizedBox(height: 24),

              // Operational Fleet Distribution Section
              _buildFleetOverviewCard(context, ref, cachedMetrics),
            ],
          ),
        ),
      ),
    );
  }

  String _shareLabel(int count, int total) {
    if (total <= 0) return '0%';
    return '${(count / total * 100).toStringAsFixed(0)}%';
  }

  Widget _buildMetricsGrid(
    BuildContext context,
    WidgetRef ref,
    DashboardMetricsEntity metrics,
  ) {
    final total = metrics.totalVehicles;
    final cards = [
      SummaryMetricCard(
        title: 'Total Vehicles',
        count: metrics.totalVehicles,
        subtitle: 'All registered fleet vehicles',
        badgeText: '100%',
        icon: Icons.directions_car_filled_rounded,
        accentColor: AppColors.deepBlue,
        iconBackground: const Color(0xFFE8F1F8),
        onTap: () => _navigateToVehiclesWithFilter(context, ref, null),
      ),
      SummaryMetricCard(
        title: 'Available Vehicles',
        count: metrics.availableVehicles,
        subtitle: 'Ready for assignment',
        badgeText: _shareLabel(metrics.availableVehicles, total),
        icon: Icons.check_circle_rounded,
        accentColor: AppColors.green,
        iconBackground: AppColors.successBackground,
        onTap: () => _navigateToVehiclesWithFilter(
          context,
          ref,
          VehicleStatus.AVAILABLE.name,
        ),
      ),
      SummaryMetricCard(
        title: 'Active Vehicles',
        count: metrics.activeVehicles,
        subtitle: 'Currently on duty',
        badgeText: _shareLabel(metrics.activeVehicles, total),
        icon: Icons.commute_rounded,
        accentColor: AppColors.corporateBlue,
        iconBackground: AppColors.infoBackground,
        onTap: () => _navigateToVehiclesWithFilter(
          context,
          ref,
          VehicleStatus.ACTIVE.name,
        ),
      ),
      SummaryMetricCard(
        title: 'Inactive Vehicles',
        count: metrics.inactiveVehicles,
        subtitle: 'Idle or decommissioned',
        badgeText: _shareLabel(metrics.inactiveVehicles, total),
        icon: Icons.pause_circle_outline_rounded,
        accentColor: const Color(0xFF6B7280),
        iconBackground: AppColors.surfaceSecondary,
        onTap: () => _navigateToVehiclesWithFilter(
          context,
          ref,
          VehicleStatus.INACTIVE.name,
        ),
      ),
      SummaryMetricCard(
        title: 'Under Maintenance',
        count: metrics.underMaintenance,
        subtitle: 'In servicing or repair',
        badgeText: _shareLabel(metrics.underMaintenance, total),
        icon: Icons.build_circle_outlined,
        accentColor: const Color(0xFFD97706),
        iconBackground: const Color(0xFFFEF3C7),
        onTap: () => _navigateToVehiclesWithFilter(
          context,
          ref,
          VehicleStatus.MAINTENANCE.name,
        ),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        int crossAxisCount;
        double aspectRatio;

        if (w >= 1040) {
          crossAxisCount = 5;
          aspectRatio = 1.32;
        } else if (w >= 660) {
          crossAxisCount = 3;
          aspectRatio = 1.65;
        } else if (w >= 430) {
          crossAxisCount = 2;
          aspectRatio = 1.65;
        } else {
          crossAxisCount = 1;
          aspectRatio = 2.2;
        }

        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: aspectRatio,
          children: cards,
        );
      },
    );
  }

  Widget _buildFleetOverviewCard(
    BuildContext context,
    WidgetRef ref,
    DashboardMetricsEntity? metrics,
  ) {
    final total = metrics?.totalVehicles ?? 0;
    final available = metrics?.availableVehicles ?? 0;
    final active = metrics?.activeVehicles ?? 0;
    final inactive = metrics?.inactiveVehicles ?? 0;
    final maint = metrics?.underMaintenance ?? 0;

    final availPct =
        total > 0 ? (available / total * 100).toStringAsFixed(1) : '0.0';
    final activePct =
        total > 0 ? (active / total * 100).toStringAsFixed(1) : '0.0';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Operational Fleet Distribution',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepBlue,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Availability: $availPct%  •  Active deployment: $activePct%',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              AppButton(
                label: 'View All Vehicles',
                variant: AppButtonVariant.outline,
                size: AppButtonSize.sm,
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: () =>
                    _navigateToVehiclesWithFilter(context, ref, null),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Segmented Proportional Distribution Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 12,
              width: double.infinity,
              color: AppColors.surfaceSecondary,
              child: total == 0
                  ? const SizedBox.shrink()
                  : Row(
                      children: [
                        if (available > 0)
                          Expanded(
                            flex: available,
                            child: Container(color: AppColors.green),
                          ),
                        if (active > 0)
                          Expanded(
                            flex: active,
                            child: Container(color: AppColors.corporateBlue),
                          ),
                        if (inactive > 0)
                          Expanded(
                            flex: inactive,
                            child: Container(color: const Color(0xFF9CA3AF)),
                          ),
                        if (maint > 0)
                          Expanded(
                            flex: maint,
                            child: Container(color: const Color(0xFFD97706)),
                          ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 20),
          const Divider(color: AppColors.border),
          const SizedBox(height: 16),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildLegendTile(
                context,
                ref,
                label: 'Available',
                count: available,
                total: total,
                color: AppColors.green,
                statusValue: VehicleStatus.AVAILABLE.name,
              ),
              _buildLegendTile(
                context,
                ref,
                label: 'Active',
                count: active,
                total: total,
                color: AppColors.corporateBlue,
                statusValue: VehicleStatus.ACTIVE.name,
              ),
              _buildLegendTile(
                context,
                ref,
                label: 'Inactive',
                count: inactive,
                total: total,
                color: const Color(0xFF6B7280),
                statusValue: VehicleStatus.INACTIVE.name,
              ),
              _buildLegendTile(
                context,
                ref,
                label: 'Maintenance',
                count: maint,
                total: total,
                color: const Color(0xFFD97706),
                statusValue: VehicleStatus.MAINTENANCE.name,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendTile(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required int count,
    required int total,
    required Color color,
    required String statusValue,
  }) {
    final pct = total > 0 ? (count / total * 100).toStringAsFixed(0) : '0';

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _navigateToVehiclesWithFilter(context, ref, statusValue),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.softGray,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              '$label: ',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '($pct%)',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
