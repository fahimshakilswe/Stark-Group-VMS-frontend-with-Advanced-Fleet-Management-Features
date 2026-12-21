import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:stark_vms_frontend/core/router/route_names.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/utils/formatters.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/core/widgets/error_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/page_header.dart';
import 'package:stark_vms_frontend/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:stark_vms_frontend/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:stark_vms_frontend/features/dashboard/presentation/widgets/summary_metric_card.dart';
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
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final cached = summaryAsync.asData?.value;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Fleet Dashboard',
                subtitle:
                    'Real-time overview of fleet statistics, vehicle statuses, document expiry, maintenance and drivers.',
                breadcrumbs: const [
                  BreadcrumbItem(label: 'Stark Group VMS'),
                  BreadcrumbItem(label: 'Dashboard'),
                ],
                actions: [
                  AppButton(
                    label: 'Refresh',
                    variant: AppButtonVariant.outline,
                    icon: Icons.refresh_rounded,
                    isLoading: summaryAsync.isLoading ||
                        summaryAsync.isRefreshing,
                    onPressed: (summaryAsync.isLoading ||
                            summaryAsync.isRefreshing)
                        ? null
                        : () => ref.invalidate(dashboardSummaryProvider),
                  ),
                  AppButton(
                    label: 'Register Vehicle',
                    icon: Icons.add_rounded,
                    onPressed: () => context.go(AppRoutes.addVehicle),
                  ),
                ],
              ),

              if (cached != null)
                _buildDashboardBody(context, ref, cached)
              else if (summaryAsync.isLoading)
                Skeletonizer(
                  enabled: true,
                  child: _buildDashboardBody(
                    context,
                    ref,
                    const DashboardSummaryEntity(totalVehicles: 20),
                  ),
                )
              else if (summaryAsync.hasError)
                ErrorStateView(
                  title: 'Unable to load fleet summary metrics',
                  message: summaryAsync.error.toString(),
                  onRetry: () => ref.invalidate(dashboardSummaryProvider),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardBody(
    BuildContext context,
    WidgetRef ref,
    DashboardSummaryEntity s,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('Vehicle Statistics'),
        const SizedBox(height: 10),
        _metricsGrid(
          context,
          ref,
          [
            SummaryMetricCard(
              title: 'Total Vehicles',
              count: s.totalVehicles,
              subtitle: 'All registered fleet vehicles',
              badgeText: '100%',
              icon: Icons.directions_car_filled_rounded,
              accentColor: AppColors.deepBlue,
              iconBackground: const Color(0xFFE8F1F8),
              onTap: () => _navigateToVehiclesWithFilter(context, ref, null),
            ),
            SummaryMetricCard(
              title: 'Active Vehicles',
              count: s.activeVehicles,
              subtitle: 'Currently on duty',
              badgeText: _share(s.activeVehicles, s.totalVehicles),
              icon: Icons.commute_rounded,
              accentColor: AppColors.corporateBlue,
              iconBackground: AppColors.infoBackground,
              onTap: () => _navigateToVehiclesWithFilter(
                  context, ref, VehicleStatus.ACTIVE.name),
            ),
            SummaryMetricCard(
              title: 'Inactive Vehicles',
              count: s.inactiveVehicles,
              subtitle: 'Idle or decommissioned',
              badgeText: _share(s.inactiveVehicles, s.totalVehicles),
              icon: Icons.pause_circle_outline_rounded,
              accentColor: const Color(0xFF6B7280),
              iconBackground: AppColors.surfaceSecondary,
              onTap: () => _navigateToVehiclesWithFilter(
                  context, ref, VehicleStatus.INACTIVE.name),
            ),
            SummaryMetricCard(
              title: 'Under Maintenance',
              count: s.maintenanceVehicles,
              subtitle: 'In servicing or repair',
              badgeText: _share(s.maintenanceVehicles, s.totalVehicles),
              icon: Icons.build_circle_outlined,
              accentColor: const Color(0xFFD97706),
              iconBackground: const Color(0xFFFEF3C7),
              onTap: () => _navigateToVehiclesWithFilter(
                  context, ref, VehicleStatus.MAINTENANCE.name),
            ),
            if (s.availableVehicles > 0)
              SummaryMetricCard(
                title: 'Available Vehicles',
                count: s.availableVehicles,
                subtitle: 'Ready for assignment',
                badgeText: _share(s.availableVehicles, s.totalVehicles),
                icon: Icons.check_circle_rounded,
                accentColor: AppColors.green,
                iconBackground: AppColors.successBackground,
                onTap: () => _navigateToVehiclesWithFilter(
                    context, ref, VehicleStatus.AVAILABLE.name),
              ),
          ],
        ),
        const SizedBox(height: 24),

        _sectionTitle('Document Expiry'),
        const SizedBox(height: 10),
        _metricsGrid(
          context,
          ref,
          [
            SummaryMetricCard(
              title: 'Expired Documents',
              count: s.expiredDocuments,
              subtitle: 'Require immediate renewal',
              icon: Icons.error_outline_rounded,
              accentColor: AppColors.red,
              iconBackground: AppColors.destructiveBackground,
              onTap: () => context.go(AppRoutes.documentExpiry),
            ),
            SummaryMetricCard(
              title: 'Expiring Soon',
              count: s.expiringSoonDocuments,
              subtitle: 'Within ${s.documentExpiryWarningDays} days',
              icon: Icons.warning_amber_rounded,
              accentColor: const Color(0xFFB45309),
              iconBackground: AppColors.warningBackground,
              onTap: () => context.go(AppRoutes.documentExpiry),
            ),
            SummaryMetricCard(
              title: 'Valid Documents',
              count: s.validDocuments,
              subtitle: 'Currently valid',
              icon: Icons.verified_rounded,
              accentColor: AppColors.green,
              iconBackground: AppColors.successBackground,
              onTap: () => context.go(AppRoutes.documentExpiry),
            ),
            SummaryMetricCard(
              title: 'Total Documents',
              count: s.totalDocuments,
              subtitle: '${s.noExpiryDateDocuments} without expiry date',
              icon: Icons.folder_copy_outlined,
              accentColor: AppColors.deepBlue,
              iconBackground: AppColors.infoBackground,
              onTap: () => context.go(AppRoutes.documentExpiry),
            ),
          ],
        ),
        const SizedBox(height: 24),

        _sectionTitle('Maintenance & Drivers'),
        const SizedBox(height: 10),
        _metricsGrid(
          context,
          ref,
          [
            SummaryMetricCard(
              title: 'Maintenance Records',
              count: s.totalMaintenanceRecords,
              subtitle: 'Total logged maintenance',
              icon: Icons.build_outlined,
              accentColor: const Color(0xFFD97706),
              iconBackground: const Color(0xFFFEF3C7),
              onTap: () => _navigateToVehiclesWithFilter(context, ref, null),
            ),
            _moneyMetricCard(
              title: 'Total Maintenance Cost',
              amount: s.totalMaintenanceCost,
              subtitle:
                  'Avg ${Formatters.formatCurrency(s.averageMaintenanceCost)} per record',
              icon: Icons.payments_outlined,
              accentColor: AppColors.deepBlue,
              iconBackground: AppColors.infoBackground,
            ),
            SummaryMetricCard(
              title: 'Total Drivers',
              count: s.totalDrivers,
              subtitle: '${s.activeDrivers} active • ${s.nonActiveDrivers} inactive',
              icon: Icons.badge_outlined,
              accentColor: AppColors.corporateBlue,
              iconBackground: AppColors.infoBackground,
              onTap: () => context.go(AppRoutes.drivers),
            ),
            SummaryMetricCard(
              title: 'Assigned Drivers',
              count: s.vehiclesWithAssignedDriver,
              subtitle: s.driversWithExpiredLicence > 0
                  ? '${s.driversWithExpiredLicence} expired licence(s)'
                  : 'Vehicles with active driver',
              icon: Icons.assignment_ind_outlined,
              accentColor: AppColors.green,
              iconBackground: AppColors.successBackground,
              onTap: () => context.go(AppRoutes.drivers),
            ),
          ],
        ),
        const SizedBox(height: 24),

        _fleetOverviewCard(context, ref, s),
        if (s.maintenanceCostByType.isNotEmpty) ...[
          const SizedBox(height: 20),
          _maintenanceBreakdownCard(s),
        ],
      ],
    );
  }

  Widget _sectionTitle(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.deepBlue,
        letterSpacing: -0.1,
      ),
    );
  }

  String _share(int count, int total) {
    if (total <= 0) return '0%';
    return '${(count / total * 100).toStringAsFixed(0)}%';
  }

  Widget _metricsGrid(
    BuildContext context,
    WidgetRef ref,
    List<Widget> cards,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        int crossAxisCount;
        double aspectRatio;
        if (w >= 1040) {
          crossAxisCount = cards.length >= 4 ? 4 : cards.length;
          aspectRatio = 1.55;
        } else if (w >= 660) {
          crossAxisCount = 2;
          aspectRatio = 1.85;
        } else if (w >= 430) {
          crossAxisCount = 2;
          aspectRatio = 1.5;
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

  Widget _moneyMetricCard({
    required String title,
    required double amount,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required Color iconBackground,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 3.5, color: accentColor),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: iconBackground,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(icon, color: accentColor, size: 20),
                      ),
                    ],
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      Formatters.formatCurrency(amount),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fleetOverviewCard(
    BuildContext context,
    WidgetRef ref,
    DashboardSummaryEntity s,
  ) {
    final total = s.totalVehicles;
    final available = s.availableVehicles;
    final active = s.activeVehicles;
    final inactive = s.inactiveVehicles;
    final maint = s.maintenanceVehicles;

    final availPct =
        total > 0 ? (available / total * 100).toStringAsFixed(1) : '0.0';
    final activePct =
        total > 0 ? (active / total * 100).toStringAsFixed(1) : '0.0';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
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
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Available: $availPct%  •  Active deployment: $activePct%',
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
              _legendTile(
                context,
                ref,
                label: 'Available',
                count: available,
                total: total,
                color: AppColors.green,
                statusValue: VehicleStatus.AVAILABLE.name,
              ),
              _legendTile(
                context,
                ref,
                label: 'Active',
                count: active,
                total: total,
                color: AppColors.corporateBlue,
                statusValue: VehicleStatus.ACTIVE.name,
              ),
              _legendTile(
                context,
                ref,
                label: 'Inactive',
                count: inactive,
                total: total,
                color: const Color(0xFF6B7280),
                statusValue: VehicleStatus.INACTIVE.name,
              ),
              _legendTile(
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

  Widget _maintenanceBreakdownCard(DashboardSummaryEntity s) {
    final entries = s.maintenanceCostByType.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = entries.isEmpty ? 1.0 : entries.first.value;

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
            'Maintenance Cost by Type',
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: AppColors.deepBlue,
            ),
          ),
          const SizedBox(height: 16),
          ...entries.map((e) {
            final ratio = maxVal > 0 ? e.value / maxVal : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 160,
                    child: Text(
                      e.key,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.charcoal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 9,
                        value: ratio,
                        backgroundColor: AppColors.surfaceSecondary,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.corporateBlue),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 110,
                    child: Text(
                      Formatters.formatCurrency(e.value),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepBlue,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _legendTile(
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
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
