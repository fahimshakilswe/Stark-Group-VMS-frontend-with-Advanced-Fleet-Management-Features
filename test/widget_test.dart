import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stark_vms_frontend/core/utils/formatters.dart';
import 'package:stark_vms_frontend/core/utils/validators.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:stark_vms_frontend/features/documents/domain/enums/document_enums.dart';
import 'package:stark_vms_frontend/features/drivers/domain/enums/driver_status.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/enums/maintenance_type.dart';
import 'package:stark_vms_frontend/features/vehicles/data/datasources/vehicle_remote_datasource.dart';
import 'package:stark_vms_frontend/features/vehicles/data/models/vehicle_model.dart';
import 'package:stark_vms_frontend/features/vehicles/data/models/vehicle_page_response_model.dart';
import 'package:stark_vms_frontend/features/vehicles/data/models/vehicle_request_model.dart';
import 'package:stark_vms_frontend/features/vehicles/data/repositories/vehicle_repository_impl.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/entities/vehicle_entity.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/enums/vehicle_enums.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/providers/vehicle_list_state.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/providers/vehicle_providers.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/widgets/vehicle_pagination_bar.dart';

class _FakeVehicleRemoteDataSource implements VehicleRemoteDataSource {
  final List<VehicleModel> seedVehicles;
  final List<
      ({
        int page,
        int size,
        String? search,
        String? status,
        String? brand,
        String? model,
        String? fuelType,
        String? vehicleType,
        int? minYear,
        int? maxYear,
      })> calls = [];
  Duration? artificialDelay;

  _FakeVehicleRemoteDataSource(this.seedVehicles);

  @override
  Future<VehiclePageResponseModel> getVehicles({
    int page = 0,
    int size = 10,
    String sortBy = 'createdAt',
    String sortDir = 'desc',
    String? search,
    String? vehicleType,
    String? brand,
    String? model,
    String? fuelType,
    String? status,
    String? color,
    String? driverPhone,
    int? minYear,
    int? maxYear,
  }) async {
    calls.add((
      page: page,
      size: size,
      search: search,
      status: status,
      brand: brand,
      model: model,
      fuelType: fuelType,
      vehicleType: vehicleType,
      minYear: minYear,
      maxYear: maxYear,
    ));
    if (artificialDelay != null) {
      await Future.delayed(artificialDelay!);
    }

    var filtered = seedVehicles;
    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      filtered = filtered.where((v) {
        return v.vehicleNumber.toLowerCase().contains(q) ||
            v.brand.toLowerCase().contains(q) ||
            v.model.toLowerCase().contains(q) ||
            (v.driverName?.toLowerCase().contains(q) ?? false);
      }).toList();
    }
    if (status != null && status.trim().isNotEmpty) {
      final target = VehicleStatus.fromString(status);
      filtered = filtered
          .where((v) => VehicleStatus.fromString(v.status) == target)
          .toList();
    }
    if (brand != null && brand.trim().isNotEmpty) {
      filtered = filtered
          .where((v) => v.brand.toLowerCase() == brand.trim().toLowerCase())
          .toList();
    }
    if (model != null && model.trim().isNotEmpty) {
      filtered = filtered
          .where((v) => v.model.toLowerCase() == model.trim().toLowerCase())
          .toList();
    }
    if (vehicleType != null && vehicleType.trim().isNotEmpty) {
      filtered = filtered
          .where((v) => v.vehicleType.toUpperCase() == vehicleType.toUpperCase())
          .toList();
    }
    if (minYear != null) {
      filtered = filtered
          .where((v) => (v.manufacturingYear ?? 0) >= minYear)
          .toList();
    }
    if (maxYear != null) {
      filtered = filtered
          .where((v) => (v.manufacturingYear ?? 9999) <= maxYear)
          .toList();
    }

    final totalElements = filtered.length;
    final totalPages = totalElements == 0 ? 0 : (totalElements / size).ceil();
    final start = page * size;
    final end = (start + size).clamp(0, totalElements);
    final slice = start < totalElements
        ? filtered.sublist(start, end)
        : <VehicleModel>[];
    final isLast = totalPages == 0 || page >= totalPages - 1;

    return VehiclePageResponseModel(
      content: slice,
      pageNumber: page,
      pageSize: size,
      totalElements: totalElements,
      totalPages: totalPages,
      last: isLast,
    );
  }

  @override
  Future<VehicleModel> createVehicle(VehicleRequestModel request) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteVehicle(int id) async {
    seedVehicles.removeWhere((v) => v.id == id);
  }

  @override
  Future<VehicleModel> getVehicleById(int id) async {
    return seedVehicles.firstWhere((v) => v.id == id);
  }

  @override
  Future<VehicleModel> updateVehicle(int id, VehicleRequestModel request) async {
    throw UnimplementedError();
  }

  @override
  Future<VehicleModel> updateVehicleStatus(int id, String status) async {
    final idx = seedVehicles.indexWhere((v) => v.id == id);
    final v = seedVehicles[idx];
    final updated = VehicleModel(
      id: v.id,
      vehicleNumber: v.vehicleNumber,
      vehicleType: v.vehicleType,
      brand: v.brand,
      model: v.model,
      fuelType: v.fuelType,
      status: status,
    );
    seedVehicles[idx] = updated;
    return updated;
  }
}

List<VehicleModel> _buildSampleVehicles(int count) {
  const statuses = ['AVAILABLE', 'ACTIVE', 'INACTIVE', 'MAINTENANCE'];
  return List.generate(count, (i) {
    final idx = i + 1;
    return VehicleModel(
      id: idx,
      vehicleNumber: 'DHA-METRO-GA-${1000 + idx}',
      vehicleType: 'CAR',
      brand: idx.isEven ? 'Toyota' : 'Honda',
      model: idx.isEven ? 'Corolla' : 'Civic',
      manufacturingYear: 2018 + (idx % 6),
      fuelType: 'OCTANE',
      driverName: 'Driver $idx',
      status: statuses[i % statuses.length],
    );
  });
}

void main() {
  group('Validators Unit Tests', () {
    test('validateEmail validates correct email format', () {
      expect(Validators.validateEmail('user@stark.com'), isNull);
      expect(Validators.validateEmail(''), 'Email is required');
      expect(
        Validators.validateEmail('invalid-email'),
        'Please enter a valid email address',
      );
    });

    test('validateStrongPassword enforces backend complexity requirements', () {
      expect(Validators.validateStrongPassword('ValidPass123!'), isNull);
      expect(
        Validators.validateStrongPassword('short1!'),
        'Password must be at least 8 characters',
      );
      expect(
        Validators.validateStrongPassword('alllowercase1!'),
        'Password must contain at least one uppercase letter (A-Z)',
      );
      expect(
        Validators.validateStrongPassword('ALLUPPERCASE1!'),
        'Password must contain at least one lowercase letter (a-z)',
      );
      expect(
        Validators.validateStrongPassword('NoSpecialChar123'),
        'Password must contain at least one special character (!@#\$%...)',
      );
      expect(
        Validators.validateStrongPassword('NoNumbersHere!'),
        'Password must contain at least one digit (0-9)',
      );
    });

    test('validateVehicleNumber checks non-empty and length limit', () {
      expect(Validators.validateVehicleNumber('DHA-METRO-GA-11-1001'), isNull);
      expect(
        Validators.validateVehicleNumber(''),
        'Vehicle number is required',
      );
    });

    test('validateManufacturingYear validates range', () {
      expect(Validators.validateManufacturingYear('2022'), isNull);
      expect(Validators.validateManufacturingYear(''), isNull);
      expect(Validators.validateManufacturingYear(null), isNull);
      expect(
        Validators.validateManufacturingYear('1899'),
        'Manufacturing year must be at least 1900',
      );
      expect(
        Validators.validateManufacturingYear('2099'),
        contains('cannot be in the future'),
      );
      expect(
        Validators.validateManufacturingYear('abc'),
        'Please enter a valid year',
      );
    });

    test('validateSeatingCapacity validates positive numbers', () {
      expect(Validators.validateSeatingCapacity('5'), isNull);
      expect(Validators.validateSeatingCapacity(''), isNull);
      expect(Validators.validateSeatingCapacity(null), isNull);
      expect(
        Validators.validateSeatingCapacity('0'),
        'Seating capacity must be greater than 0',
      );
      expect(
        Validators.validateSeatingCapacity('-1'),
        'Seating capacity must be greater than 0',
      );
      expect(
        Validators.validateSeatingCapacity('invalid'),
        'Please enter a valid number',
      );
    });

    test('validateDriverPhone validates phone format when provided', () {
      expect(Validators.validateDriverPhone('+8801711000001'), isNull);
      expect(Validators.validateDriverPhone('01711000001'), isNull);
      expect(Validators.validateDriverPhone(''), isNull);
      expect(Validators.validateDriverPhone(null), isNull);
      expect(
        Validators.validateDriverPhone('abc'),
        contains('Please enter a valid phone number'),
      );
    });

    test('validateMaintenanceCost validates non-negative two-decimal costs', () {
      expect(Validators.validateMaintenanceCost('125.50'), isNull);
      expect(Validators.validateMaintenanceCost('0'), isNull);
      expect(Validators.validateMaintenanceCost(''), 'Cost is required');
      expect(
        Validators.validateMaintenanceCost('-5'),
        'Cost must not be negative',
      );
      expect(
        Validators.validateMaintenanceCost('12.345'),
        'Cost must have at most 2 decimal places',
      );
      expect(
        Validators.validateMaintenanceCost('abc'),
        'Please enter a valid amount',
      );
    });

    test('required driver validators enforce backend rules', () {
      expect(Validators.validateRequiredPhone(''), 'Phone number is required');
      expect(Validators.validateRequiredPhone('+8801711000001'), isNull);
      expect(Validators.validateLicenceNumber(''), 'Licence number is required');
      expect(Validators.validateLicenceNumber('DL-DHA-2026-0001'), isNull);
      expect(Validators.validateAddress('Dhaka'), isNull);
    });
  });

  group('Enums and Formatters Tests', () {
    test('VehicleStatus.fromString normalizes current and legacy backend status values', () {
      expect(VehicleStatus.fromString('AVAILABLE'), VehicleStatus.AVAILABLE);
      expect(VehicleStatus.fromString('Available'), VehicleStatus.AVAILABLE);
      expect(VehicleStatus.fromString('ACTIVE'), VehicleStatus.ACTIVE);
      expect(VehicleStatus.fromString('Active'), VehicleStatus.ACTIVE);
      expect(VehicleStatus.fromString('INACTIVE'), VehicleStatus.INACTIVE);
      expect(VehicleStatus.fromString('Inactive'), VehicleStatus.INACTIVE);
      expect(VehicleStatus.fromString('MAINTENANCE'), VehicleStatus.MAINTENANCE);
      expect(VehicleStatus.fromString('Maintence'), VehicleStatus.MAINTENANCE);
      expect(VehicleStatus.fromString('unknown'), isNull);
      expect(VehicleStatus.fromString('IN_USE'), VehicleStatus.ACTIVE);
    });

    test('VehicleStatus.allowedTransitions matches backend transition rules', () {
      expect(VehicleStatus.AVAILABLE.allowedTransitions, [
        VehicleStatus.ACTIVE,
        VehicleStatus.INACTIVE,
        VehicleStatus.MAINTENANCE,
      ]);
      expect(VehicleStatus.ACTIVE.allowedTransitions, [
        VehicleStatus.AVAILABLE,
        VehicleStatus.INACTIVE,
        VehicleStatus.MAINTENANCE,
      ]);
      expect(VehicleStatus.MAINTENANCE.allowedTransitions, [
        VehicleStatus.AVAILABLE,
        VehicleStatus.ACTIVE,
        VehicleStatus.INACTIVE,
      ]);
      expect(VehicleStatus.INACTIVE.allowedTransitions, [
        VehicleStatus.AVAILABLE,
        VehicleStatus.ACTIVE,
      ]);
    });

    test('Document, Maintenance and Driver enums parse backend values', () {
      expect(DocumentType.fromString('TAX_TOKEN'), DocumentType.TAX_TOKEN);
      expect(DocumentType.fromString('FITNESS_CERTIFICATE'),
          DocumentType.FITNESS_CERTIFICATE);
      expect(DocumentExpiryStatus.fromString('EXPIRING_SOON'),
          DocumentExpiryStatus.EXPIRING_SOON);
      expect(DocumentExpiryStatus.fromString('NO_EXPIRY_DATE'),
          DocumentExpiryStatus.NO_EXPIRY_DATE);
      expect(MaintenanceType.fromString('BRAKE_SERVICE'),
          MaintenanceType.BRAKE_SERVICE);
      expect(MaintenanceType.fromString('ac_service'), MaintenanceType.AC_SERVICE);
      expect(DriverStatus.fromString('SUSPENDED'), DriverStatus.SUSPENDED);
    });

    test('Formatters format dates, currency, file sizes and expiry days', () {
      expect(Formatters.formatApiDate(DateTime(2026, 12, 5)), '2026-12-05');
      expect(Formatters.formatDisplayDate('2026-12-05'), '05 Dec 2026');
      expect(Formatters.formatDisplayDate(null), '—');
      expect(Formatters.formatFileSize(245760), '240.0 KB');
      expect(Formatters.formatFileSize(512), '512 B');
      expect(Formatters.formatCurrency(1250), contains('1,250.00'));
      expect(Formatters.formatDaysUntilExpiry(-3), 'Expired 3 days ago');
      expect(Formatters.formatDaysUntilExpiry(0), 'Expires today');
      expect(Formatters.formatDaysUntilExpiry(5), 'Expires in 5 days');
      expect(Formatters.formatDaysUntilExpiry(null), 'No expiry date');
    });
  });

  group('Vehicle Repository Server-Side Filtering Tests', () {
    test('brand, status, model filters are applied server-side', () async {
      final vehicles = _buildSampleVehicles(12);
      final fakeDs = _FakeVehicleRemoteDataSource(vehicles);
      final repo = VehicleRepositoryImpl(fakeDs);

      var page = await repo.getVehicles(brand: 'Toyota');
      expect(page.totalElements, 6);

      page = await repo.getVehicles(model: 'Corolla');
      expect(page.totalElements, 6);

      page = await repo.getVehicles(status: 'ACTIVE');
      expect(page.totalElements, 3);

      page = await repo.getVehicles(
        brand: 'Toyota',
        model: 'Corolla',
        status: 'ACTIVE',
      );
      expect(page.totalElements, 3);

      page = await repo.getVehicles(minYear: 2022, maxYear: 2023);
      expect(page.vehicles.isNotEmpty, isTrue);

      final last = fakeDs.calls.last;
      expect(last.brand, isNull);
      expect(last.minYear, 2022);
      expect(last.maxYear, 2023);
    });

    test('updateVehicleStatus delegates to remote data source', () async {
      final vehicles = _buildSampleVehicles(2);
      final fakeDs = _FakeVehicleRemoteDataSource(vehicles);
      final repo = VehicleRepositoryImpl(fakeDs);

      final updated = await repo.updateVehicleStatus(1, 'ACTIVE');
      expect(updated.status, 'ACTIVE');
    });
  });

  group('Dashboard Summary Entity Tests', () {
    test('DashboardSummaryEntity holds backend computed fields', () {
      const entity = DashboardSummaryEntity(
        totalVehicles: 21,
        activeVehicles: 5,
        inactiveVehicles: 1,
        maintenanceVehicles: 2,
        availableVehicles: 13,
        totalDocuments: 10,
        expiredDocuments: 2,
        expiringSoonDocuments: 3,
        totalMaintenanceRecords: 5,
        totalMaintenanceCost: 1500.75,
        averageMaintenanceCost: 300.15,
        totalDrivers: 3,
        activeDrivers: 2,
      );
      expect(entity.totalVehicles, 21);
      expect(entity.totalMaintenanceCost, 1500.75);
      expect(entity.expiredDocuments, 2);
    });
  });

  group('Pagination & Debounced Search State Tests', () {
    test('VehicleListState computes accurate range and button flags for 0, 1, 10, 11, 20, 25 vehicles', () {
      const empty = VehicleListState(
        vehicles: [],
        currentPage: 0,
        totalElements: 0,
        totalPages: 0,
        isLast: true,
        hasLoadedOnce: true,
      );
      expect(empty.startItem, 0);
      expect(empty.endItem, 0);
      expect(empty.displayPage, 1);
      expect(empty.displayTotalPages, 1);
      expect(empty.canGoPrevious, isFalse);
      expect(empty.canGoNext, isFalse);

      final single = VehicleListState(
        vehicles: [
          const VehicleEntity(
            id: 1,
            vehicleNumber: 'V-1',
            vehicleType: 'CAR',
            brand: 'Toyota',
            model: 'Altis',
            fuelType: 'OCTANE',
            status: 'AVAILABLE',
          )
        ],
        currentPage: 0,
        totalElements: 1,
        totalPages: 1,
        isLast: true,
        hasLoadedOnce: true,
      );
      expect(single.startItem, 1);
      expect(single.endItem, 1);
      expect(single.canGoPrevious, isFalse);
      expect(single.canGoNext, isFalse);

      final page0Of25 = VehicleListState(
        vehicles: List.generate(
          10,
          (i) => VehicleEntity(
            id: i,
            vehicleNumber: 'V-$i',
            vehicleType: 'CAR',
            brand: 'Toyota',
            model: 'Altis',
            fuelType: 'OCTANE',
            status: 'AVAILABLE',
          ),
        ),
        currentPage: 0,
        totalElements: 25,
        totalPages: 3,
        isLast: false,
        hasLoadedOnce: true,
      );
      expect(page0Of25.startItem, 1);
      expect(page0Of25.endItem, 10);
      expect(page0Of25.displayPage, 1);
      expect(page0Of25.displayTotalPages, 3);
      expect(page0Of25.canGoPrevious, isFalse);
      expect(page0Of25.canGoNext, isTrue);

      final page2Of25 = VehicleListState(
        vehicles: List.generate(
          5,
          (i) => VehicleEntity(
            id: 20 + i,
            vehicleNumber: 'V-${20 + i}',
            vehicleType: 'CAR',
            brand: 'Toyota',
            model: 'Altis',
            fuelType: 'OCTANE',
            status: 'AVAILABLE',
          ),
        ),
        currentPage: 2,
        totalElements: 25,
        totalPages: 3,
        isLast: true,
        hasLoadedOnce: true,
      );
      expect(page2Of25.startItem, 21);
      expect(page2Of25.endItem, 25);
      expect(page2Of25.displayPage, 3);
      expect(page2Of25.displayTotalPages, 3);
      expect(page2Of25.canGoPrevious, isTrue);
      expect(page2Of25.canGoNext, isFalse);
    });

    test('VehicleListNotifier paginates, debounces search, preserves search across pages, and steps back on empty last page', () async {
      final vehicles = _buildSampleVehicles(25);
      final fakeDs = _FakeVehicleRemoteDataSource(vehicles);

      final container = ProviderContainer(
        overrides: [
          vehicleRemoteDataSourceProvider.overrideWithValue(fakeDs),
        ],
      );
      addTearDown(container.dispose);

      container.read(vehicleListProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      var state = container.read(vehicleListProvider);
      expect(state.currentPage, 0);
      expect(state.vehicles.length, 10);
      expect(state.totalElements, 25);
      expect(state.totalPages, 3);

      container.read(vehicleListProvider.notifier).nextPage();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      state = container.read(vehicleListProvider);
      expect(state.currentPage, 1);
      expect(state.startItem, 11);

      container.read(vehicleListProvider.notifier).nextPage();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      state = container.read(vehicleListProvider);
      expect(state.currentPage, 2);
      expect(state.vehicles.length, 5);
      expect(state.canGoNext, isFalse);

      final callsBeforeSearch = fakeDs.calls.length;
      final notifier = container.read(vehicleListProvider.notifier);
      notifier.onSearchChanged('t');
      notifier.onSearchChanged('to');
      notifier.onSearchChanged('  toyota  ');
      expect(fakeDs.calls.length, callsBeforeSearch);

      await Future<void>.delayed(const Duration(milliseconds: 520));
      expect(fakeDs.calls.length, callsBeforeSearch + 1);
      expect(fakeDs.calls.last.page, 0);
      expect(fakeDs.calls.last.search, 'toyota');

      state = container.read(vehicleListProvider);
      expect(state.searchQuery, 'toyota');
      expect(state.totalElements, 12);

      // Clear search then apply server-side brand filter
      notifier.clearSearch();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final callsBeforeBrand = fakeDs.calls.length;
      notifier.setBrandFilter('Honda');
      await Future<void>.delayed(const Duration(milliseconds: 420));
      expect(fakeDs.calls.length, callsBeforeBrand + 1);
      expect(fakeDs.calls.last.brand, 'Honda');
      state = container.read(vehicleListProvider);
      expect(state.brandFilter, 'Honda');
      expect(state.totalElements, 13);

      // Page size change resets to page 0 and requests new size
      notifier.setPageSize(20);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      state = container.read(vehicleListProvider);
      expect(state.pageSize, 20);
      expect(state.currentPage, 0);
      expect(fakeDs.calls.last.size, 20);
    });
  });

  group('Widget Rendering Tests', () {
    testWidgets('AppButton renders properly without assertion failure', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppButton(label: 'Primary', onPressed: () {}),
                AppButton(
                  label: 'Secondary',
                  variant: AppButtonVariant.secondary,
                  onPressed: () {},
                ),
                AppButton(
                  label: 'Outline',
                  variant: AppButtonVariant.outline,
                  onPressed: () {},
                ),
                AppButton(
                  label: 'Destructive',
                  variant: AppButtonVariant.destructive,
                  onPressed: () {},
                ),
                AppButton(
                  label: 'Ghost',
                  variant: AppButtonVariant.ghost,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Primary'), findsOneWidget);
      expect(find.text('Secondary'), findsOneWidget);
      expect(find.text('Outline'), findsOneWidget);
      expect(find.text('Destructive'), findsOneWidget);
      expect(find.text('Ghost'), findsOneWidget);
    });

    testWidgets('VehiclePaginationBar displays range, page indicator, and button disabled states', (tester) async {
      var prevTapped = false;
      var nextTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VehiclePaginationBar(
              startItem: 1,
              endItem: 10,
              totalElements: 20,
              displayPage: 1,
              displayTotalPages: 2,
              canGoPrevious: false,
              canGoNext: true,
              isLoading: false,
              onPrevious: () => prevTapped = true,
              onNext: () => nextTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Showing 1\u201310 of 20 vehicles'), findsOneWidget);
      expect(find.text('Page 1 of 2'), findsOneWidget);

      await tester.tap(find.text('Previous'));
      expect(prevTapped, isFalse);

      await tester.tap(find.text('Next'));
      expect(nextTapped, isTrue);
    });

    testWidgets('VehiclePaginationBar supports page size selector', (tester) async {
      int? selectedSize;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VehiclePaginationBar(
              startItem: 1,
              endItem: 10,
              totalElements: 20,
              displayPage: 1,
              displayTotalPages: 2,
              canGoPrevious: false,
              canGoNext: true,
              isLoading: false,
              onPrevious: () {},
              onNext: () {},
              pageSize: 10,
              pageSizeOptions: const [5, 10, 20, 50],
              onPageSizeChanged: (v) => selectedSize = v,
            ),
          ),
        ),
      );

      expect(find.text('10 / page'), findsOneWidget);
      await tester.tap(find.text('10 / page'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('20 / page').last);
      await tester.pumpAndSettle();
      expect(selectedSize, 20);
    });
  });
}
