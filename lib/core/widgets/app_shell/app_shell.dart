import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stark_vms_frontend/core/config/env_config.dart';
import 'package:stark_vms_frontend/core/router/route_names.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/widgets/app_shell/app_sidebar.dart';
import 'package:stark_vms_frontend/core/widgets/confirm_dialog.dart';
import 'package:stark_vms_frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:stark_vms_frontend/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/driver_providers.dart';
import 'package:stark_vms_frontend/features/mock_data/mock_data_seeder.dart';

/// Top-level application shell with responsive sidebar navigation and content frame.
class AppShell extends ConsumerStatefulWidget {
  final Widget child;

  const AppShell({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _mockSeedStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _seedMockData());
  }

  /// Best-effort idempotent seeding of demo drivers (from existing vehicle
  /// driver names), vehicle documents, and maintenance history when the backend
  /// tables are empty. Failures are ignored.
  Future<void> _seedMockData() async {
    if (_mockSeedStarted || !mounted) return;
    _mockSeedStarted = true;
    try {
      final seeder = ref.read(mockDataSeederProvider);
      final createdDrivers = await seeder.ensureMockDrivers();
      final createdDocs = await seeder.ensureMockDocumentsForFirstVehicles();
      final createdMaintenance =
          await seeder.ensureMockMaintenanceForFirstVehicles();
      if (!mounted) return;
      if (createdDrivers > 0) {
        ref.invalidate(driverListProvider);
      }
      if (createdDrivers > 0 || createdDocs > 0 || createdMaintenance > 0) {
        ref.invalidate(dashboardSummaryProvider);
      }
    } catch (_) {
      // Mock seeding is best-effort and must never disrupt the shell.
    }
  }

  String _getPageTitle(String location) {
    if (location == AppRoutes.dashboard) {
      return 'Fleet Dashboard';
    } else if (location == AppRoutes.vehicles) {
      return 'Vehicle Fleet Management';
    } else if (location == AppRoutes.addVehicle) {
      return 'Register New Vehicle';
    } else if (location.startsWith('/vehicles/edit')) {
      return 'Edit Vehicle Details';
    } else if (location.startsWith('/vehicles') &&
        location.endsWith('/maintenance/add')) {
      return 'Add Maintenance Record';
    } else if (location.startsWith('/vehicles') &&
        location.contains('/maintenance/edit')) {
      return 'Edit Maintenance Record';
    } else if (location.startsWith('/vehicles/')) {
      return 'Vehicle Details';
    } else if (location == AppRoutes.documentExpiry) {
      return 'Document Expiry Tracking';
    } else if (location == AppRoutes.drivers) {
      return 'Driver Management';
    } else if (location == AppRoutes.addDriver) {
      return 'Add Driver';
    } else if (location.startsWith('/drivers/edit')) {
      return 'Edit Driver';
    } else if (location.startsWith('/drivers/')) {
      return 'Driver Details';
    }
    return EnvConfig.appName;
  }

  Future<void> _handleLogout() async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Log out',
      message: 'Are you sure you want to log out of Stark VMS?',
      confirmLabel: 'Log out',
      isDestructive: true,
    );

    if (confirmed == true && mounted) {
      await ref.read(authNotifierProvider.notifier).logout();
      if (mounted) {
        context.go(AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1024;
    final isTablet = width >= 768 && width < 1024;
    final isMobile = width < 768;

    final location = GoRouterState.of(context).matchedLocation;
    final pageTitle = _getPageTitle(location);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: isMobile
          ? Drawer(
              backgroundColor: AppColors.sidebarBackground,
              child: AppSidebar(
                currentRoute: location,
                onNavigate: () => Navigator.of(context).pop(),
              ),
            )
          : null,
      body: Row(
        children: [
          // Desktop & Tablet Persistent Sidebar
          if (isDesktop)
            AppSidebar(currentRoute: location)
          else if (isTablet)
            AppSidebar(currentRoute: location, isCollapsed: true),

          // Main Content Area with Header
          Expanded(
            child: Column(
              children: [
                // Top Application Header
                Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      bottom: BorderSide(color: AppColors.border, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (isMobile) ...[
                        IconButton(
                          icon: const Icon(
                            Icons.menu_rounded,
                            color: AppColors.textPrimary,
                          ),
                          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          pageTitle,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      // Top bar quick actions
                      Tooltip(
                        message: 'Log out',
                        child: IconButton(
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          onPressed: _handleLogout,
                        ),
                      ),
                    ],
                  ),
                ),

                // Main Child View
                Expanded(
                  child: widget.child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
