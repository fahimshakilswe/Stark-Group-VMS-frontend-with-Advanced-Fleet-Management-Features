import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stark_vms_frontend/core/router/route_names.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/app_badge.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/core/widgets/confirm_dialog.dart';
import 'package:stark_vms_frontend/core/widgets/empty_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/error_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/page_header.dart';
import 'package:stark_vms_frontend/features/drivers/domain/entities/driver_entity.dart';
import 'package:stark_vms_frontend/features/drivers/domain/enums/driver_status.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/driver_providers.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/driver_state.dart';
import 'package:stark_vms_frontend/features/mock_data/mock_seed_trigger.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/widgets/vehicle_pagination_bar.dart';

class DriverListScreen extends ConsumerStatefulWidget {
  const DriverListScreen({super.key});

  @override
  ConsumerState<DriverListScreen> createState() => _DriverListScreenState();
}

class _DriverListScreenState extends ConsumerState<DriverListScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleDelete(DriverEntity driver) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Driver',
      message:
          'Are you sure you want to delete driver ${driver.fullName}? Drivers with assignment history cannot be deleted.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed != true) return;
    final error = await ref
        .read(driverFormNotifierProvider.notifier)
        .deleteDriver(driver.id);
    if (!mounted) return;
    if (error == null) {
      AppToast.showSuccess(context, 'Driver deleted successfully.');
    } else {
      AppToast.showError(context, error);
    }
  }

  void _clearAll(DriverListNotifier notifier) {
    _searchController.clear();
    notifier.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(driverListProvider);
    final notifier = ref.read(driverListProvider.notifier);
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 850;

    ref.listen<DriverListState>(driverListProvider, (previous, next) {
      if (next.searchQuery.isEmpty && _searchController.text.isNotEmpty) {
        _searchController.clear();
      }
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                title: 'Driver Management',
                subtitle:
                    'Manage fleet drivers, licence expiry tracking and vehicle assignments.',
                breadcrumbs: const [
                  BreadcrumbItem(label: 'Stark Group VMS'),
                  BreadcrumbItem(label: 'Drivers'),
                ],
                actions: [
                  if (state.hasLoadedOnce)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        '${state.totalElements} ${state.totalElements == 1 ? 'driver' : 'drivers'}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepBlue,
                        ),
                      ),
                    ),
                  AppButton(
                    label: 'Add Driver',
                    icon: Icons.person_add_alt_1_rounded,
                    onPressed: () => context.go(AppRoutes.addDriver),
                  ),
                ],
              ),

              // Toolbar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 340,
                      height: 40,
                      child: TextField(
                        controller: _searchController,
                        onChanged: notifier.onSearchChanged,
                        style: const TextStyle(fontSize: 13.5),
                        decoration: InputDecoration(
                          hintText:
                              'Search by name, phone, email or licence number...',
                          hintStyle: const TextStyle(
                              fontSize: 13, color: AppColors.textMuted),
                          prefixIcon: const Icon(Icons.search_rounded,
                              size: 18, color: AppColors.deepBlue),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, size: 17),
                                  onPressed: () {
                                    _searchController.clear();
                                    notifier.clearSearch();
                                  },
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                        ),
                      ),
                    ),
                    Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: state.statusFilter ?? 'ALL',
                          items: [
                            const DropdownMenuItem(
                                value: 'ALL', child: Text('All Statuses')),
                            ...DriverStatus.values.map(
                              (s) => DropdownMenuItem(
                                value: s.name,
                                child: Text(s.displayName),
                              ),
                            ),
                          ],
                          onChanged: (v) =>
                              notifier.setStatusFilter(v == 'ALL' ? null : v),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.charcoal,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.refresh_rounded, size: 19),
                        tooltip: 'Refresh',
                        onPressed: notifier.refresh,
                      ),
                    ),
                    if (state.hasActiveFilters)
                      TextButton.icon(
                        onPressed: () => _clearAll(notifier),
                        icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                        label: const Text('Clear'),
                        style: TextButton.styleFrom(
                            foregroundColor: AppColors.red),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (state.isInitialLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                )
              else if (state.errorMessage != null && state.drivers.isEmpty)
                ErrorStateView(
                  title: 'Failed to load drivers',
                  message: state.errorMessage!,
                  onRetry: notifier.refresh,
                )
              else if (state.hasLoadedOnce && state.drivers.isEmpty) ...[
                if (!state.hasActiveFilters)
                  MockSeedTrigger(
                    onSeed: (seeder) => seeder.ensureMockDrivers(),
                    onSeeded: notifier.refresh,
                  ),
                EmptyStateView(
                  icon: Icons.badge_outlined,
                  title: 'No drivers found',
                  description: state.hasActiveFilters
                      ? 'No drivers match your search or filter criteria.'
                      : 'No drivers have been added yet. Click "Add Driver" to create the first driver.',
                  actionLabel: state.hasActiveFilters ? 'Clear Filters' : 'Add Driver',
                  onAction: state.hasActiveFilters
                      ? () => _clearAll(notifier)
                      : () => context.go(AppRoutes.addDriver),
                ),
              ] else ...[
                if (state.isPageLoading)
                  const LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: AppColors.surfaceSecondary,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.corporateBlue),
                  ),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: state.isPageLoading ? 0.65 : 1.0,
                  child: isDesktop
                      ? _buildTable(state)
                      : Column(
                          children: state.drivers
                              .map((d) => _buildMobileCard(d))
                              .toList(),
                        ),
                ),
                const SizedBox(height: 16),
                VehiclePaginationBar(
                  startItem: state.startItem,
                  endItem: state.endItem,
                  totalElements: state.totalElements,
                  displayPage: state.displayPage,
                  displayTotalPages: state.displayTotalPages,
                  canGoPrevious: state.canGoPrevious,
                  canGoNext: state.canGoNext,
                  isLoading: state.isPageLoading,
                  onPrevious: notifier.previousPage,
                  onNext: notifier.nextPage,
                  pageSize: state.pageSize,
                  pageSizeOptions: DriverListState.pageSizeOptions,
                  onPageSizeChanged: notifier.setPageSize,
                  itemUnitSingular: 'driver',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTable(DriverListState state) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 48,
          dataRowMinHeight: 56,
          dataRowMaxHeight: 62,
          headingRowColor: WidgetStateProperty.all(AppColors.softGray),
          dividerThickness: 1,
          columns: const [
            DataColumn(label: Text('NAME')),
            DataColumn(label: Text('PHONE')),
            DataColumn(label: Text('EMAIL')),
            DataColumn(label: Text('LICENCE NUMBER')),
            DataColumn(label: Text('LICENCE EXPIRY')),
            DataColumn(label: Text('STATUS')),
            DataColumn(label: Text('ACTIONS')),
          ],
          rows: state.drivers.map((driver) {
            return DataRow(
              cells: [
                DataCell(
                  InkWell(
                    onTap: () =>
                        context.go(AppRoutes.driverDetailPath(driver.id)),
                    child: Text(
                      driver.fullName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.deepBlue,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                DataCell(Text(driver.phoneNumber,
                    style: const TextStyle(fontSize: 13))),
                DataCell(Text(driver.email,
                    style: const TextStyle(fontSize: 13))),
                DataCell(Text(driver.licenceNumber,
                    style: const TextStyle(
                        fontSize: 13, fontFamily: 'monospace'))),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        driver.licenceExpiryDate,
                        style: const TextStyle(fontSize: 13),
                      ),
                      if (driver.licenceExpired) ...[
                        const SizedBox(width: 6),
                        const AppBadge(
                          label: 'Expired',
                          variant: BadgeVariant.destructive,
                        ),
                      ],
                    ],
                  ),
                ),
                DataCell(AppBadge.fromDriverStatus(driver.status)),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        tooltip: 'View driver',
                        color: AppColors.deepBlue,
                        onPressed: () =>
                            context.go(AppRoutes.driverDetailPath(driver.id)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        tooltip: 'Edit driver',
                        color: AppColors.corporateBlue,
                        onPressed: () => context
                            .go(AppRoutes.editDriverPath(driver.id)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        tooltip: 'Delete driver',
                        color: AppColors.red,
                        onPressed: () => _handleDelete(driver),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMobileCard(DriverEntity driver) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  driver.fullName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
              AppBadge.fromDriverStatus(driver.status),
            ],
          ),
          const SizedBox(height: 8),
          Text('${driver.phoneNumber} • ${driver.email}',
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(
            'Licence: ${driver.licenceNumber} (expires ${driver.licenceExpiryDate})',
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () =>
                    context.go(AppRoutes.driverDetailPath(driver.id)),
                child: const Text('Details'),
              ),
              TextButton(
                onPressed: () =>
                    context.go(AppRoutes.editDriverPath(driver.id)),
                child: const Text('Edit'),
              ),
              TextButton(
                onPressed: () => _handleDelete(driver),
                child: const Text('Delete',
                    style: TextStyle(color: AppColors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
