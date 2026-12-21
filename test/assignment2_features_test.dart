import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stark_vms_frontend/core/error/exceptions.dart';
import 'package:stark_vms_frontend/core/network/dio_client.dart';
import 'package:stark_vms_frontend/core/utils/file_picker_helper.dart';
import 'package:stark_vms_frontend/features/dashboard/data/models/dashboard_summary_model.dart';
import 'package:stark_vms_frontend/features/documents/data/models/vehicle_document_models.dart';
import 'package:stark_vms_frontend/features/documents/presentation/widgets/document_widgets.dart';
import 'package:stark_vms_frontend/features/drivers/data/models/driver_models.dart';
import 'package:stark_vms_frontend/features/drivers/domain/repositories/driver_repository.dart';
import 'package:stark_vms_frontend/features/drivers/domain/entities/driver_entity.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/driver_providers.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/vehicle_assignment_provider.dart';
import 'package:stark_vms_frontend/features/maintenance/data/models/maintenance_models.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/enums/maintenance_type.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/repositories/maintenance_repository.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/entities/maintenance_record_entity.dart';
import 'package:stark_vms_frontend/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/entities/vehicle_entity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:typed_data';

class _FakeMaintenanceRepository implements MaintenanceRepository {
  final List<MaintenanceRecordEntity> records = [];
  int _nextId = 1;

  @override
  Future<MaintenanceRecordEntity> createMaintenance({
    required int vehicleId,
    required String serviceDate,
    required String maintenanceType,
    required double cost,
    String? workshop,
    String? description,
  }) async {
    final record = MaintenanceRecordEntity(
      id: _nextId++,
      vehicleId: vehicleId,
      vehicleNumber: 'DHA-METRO-GA-11-1001',
      serviceDate: serviceDate,
      maintenanceType: maintenanceType,
      cost: cost,
      workshop: workshop,
      description: description,
    );
    records.add(record);
    return record;
  }

  @override
  Future<MaintenanceRecordPageEntity> listMaintenance(int vehicleId,
      {String? maintenanceType,
      String? fromDate,
      String? toDate,
      int page = 0,
      int size = 10,
      String sortBy = 'serviceDate',
      String sortDir = 'desc'}) async {
    return _page(page, size);
  }

  @override
  Future<MaintenanceRecordEntity> getMaintenance(
      int vehicleId, int maintenanceId) async {
    return records.firstWhere((r) => r.id == maintenanceId);
  }

  @override
  Future<MaintenanceRecordEntity> updateMaintenance({
    required int vehicleId,
    required int maintenanceId,
    required String serviceDate,
    required String maintenanceType,
    required double cost,
    String? workshop,
    String? description,
  }) async {
    final index = records.indexWhere((r) => r.id == maintenanceId);
    final updated = MaintenanceRecordEntity(
      id: maintenanceId,
      vehicleId: vehicleId,
      vehicleNumber: 'DHA-METRO-GA-11-1001',
      serviceDate: serviceDate,
      maintenanceType: maintenanceType,
      cost: cost,
      workshop: workshop,
      description: description,
    );
    records[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteMaintenance(int vehicleId, int maintenanceId) async {
    records.removeWhere((r) => r.id == maintenanceId);
  }

  @override
  Future<MaintenanceHistoryEntity> getMaintenanceHistory(
    int vehicleId, {
    String? maintenanceType,
    String? fromDate,
    String? toDate,
    int page = 0,
    int size = 10,
    String sortBy = 'serviceDate',
    String sortDir = 'desc',
  }) async {
    final filtered = maintenanceType == null
        ? records
        : records.where((r) => r.maintenanceType == maintenanceType).toList();
    final totalCost = filtered.fold<double>(0, (sum, r) => sum + r.cost);
    return MaintenanceHistoryEntity(
      vehicleId: vehicleId,
      vehicleNumber: 'DHA-METRO-GA-11-1001',
      records: _page(page, size, source: filtered),
      totalRecords: filtered.length,
      totalCost: totalCost,
      averageCost: filtered.isEmpty ? 0 : totalCost / filtered.length,
    );
  }

  MaintenanceRecordPageEntity _page(int page, int size,
      {List<MaintenanceRecordEntity>? source}) {
    final list = source ?? records;
    final total = list.length;
    final totalPages = total == 0 ? 0 : (total / size).ceil();
    final start = page * size;
    final end = (start + size).clamp(0, total);
    final slice =
        start < total ? list.sublist(start, end) : <MaintenanceRecordEntity>[];
    return MaintenanceRecordPageEntity(
      content: slice,
      pageNumber: page,
      pageSize: size,
      totalElements: total,
      totalPages: totalPages,
      isLast: totalPages == 0 || page >= totalPages - 1,
    );
  }
}

class _FakeDriverRepository implements DriverRepository {
  final List<DriverEntity> drivers = [];
  final List<DriverAssignmentEntity> assignments = [];
  int _nextDriverId = 1;

  @override
  Future<DriverEntity> createDriver({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String licenceNumber,
    required String licenceExpiryDate,
    String? address,
    required String status,
  }) async {
    final d = DriverEntity(
      id: _nextDriverId++,
      fullName: fullName,
      phoneNumber: phoneNumber,
      email: email,
      licenceNumber: licenceNumber,
      licenceExpiryDate: licenceExpiryDate,
      address: address,
      status: status,
    );
    drivers.add(d);
    return d;
  }

  @override
  Future<DriverPageEntity> getDrivers(
      {String? search,
      String? status,
      int page = 0,
      int size = 10,
      String sortBy = 'createdAt',
      String sortDir = 'desc'}) async {
    var list = drivers;
    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      list = list
          .where((d) =>
              d.fullName.toLowerCase().contains(q) ||
              d.phoneNumber.toLowerCase().contains(q) ||
              d.email.toLowerCase().contains(q) ||
              d.licenceNumber.toLowerCase().contains(q))
          .toList();
    }
    if (status != null) {
      list = list.where((d) => d.status == status).toList();
    }
    return DriverPageEntity(
      content: list,
      pageNumber: page,
      pageSize: size,
      totalElements: list.length,
      totalPages: list.isEmpty ? 0 : 1,
      isLast: true,
    );
  }

  @override
  Future<DriverEntity> getDriver(int id) async =>
      drivers.firstWhere((d) => d.id == id);

  @override
  Future<DriverEntity> updateDriver({
    required int id,
    required String fullName,
    required String phoneNumber,
    required String email,
    required String licenceNumber,
    required String licenceExpiryDate,
    String? address,
    required String status,
  }) async {
    final idx = drivers.indexWhere((d) => d.id == id);
    final updated = DriverEntity(
      id: id,
      fullName: fullName,
      phoneNumber: phoneNumber,
      email: email,
      licenceNumber: licenceNumber,
      licenceExpiryDate: licenceExpiryDate,
      address: address,
      status: status,
    );
    drivers[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteDriver(int id) async {
    drivers.removeWhere((d) => d.id == id);
  }

  @override
  Future<List<VehicleEntity>> getDriverVehicles(int driverId) async =>
      const [];

  @override
  Future<DriverAssignmentEntity> assignDriver({
    required int vehicleId,
    required int driverId,
    String? startDate,
  }) async {
    final driver = await getDriver(driverId);
    final a = DriverAssignmentEntity(
      id: assignments.length + 1,
      driverId: driverId,
      driverName: driver.fullName,
      driverPhone: driver.phoneNumber,
      licenceNumber: driver.licenceNumber,
      vehicleId: vehicleId,
      startDate: startDate ?? '2026-12-20',
      active: true,
    );
    assignments.add(a);
    return a;
  }

  @override
  Future<DriverAssignmentEntity> changeDriver({
    required int vehicleId,
    required int driverId,
    String? startDate,
  }) async {
    for (int i = 0; i < assignments.length; i++) {
      if (assignments[i].vehicleId == vehicleId && assignments[i].active) {
        final old = assignments[i];
        assignments[i] = DriverAssignmentEntity(
          id: old.id,
          driverId: old.driverId,
          driverName: old.driverName,
          vehicleId: old.vehicleId,
          startDate: old.startDate,
          endDate: startDate ?? '2026-12-20',
          active: false,
        );
      }
    }
    return assignDriver(
        vehicleId: vehicleId, driverId: driverId, startDate: startDate);
  }

  @override
  Future<void> removeDriver(int vehicleId) async {
    for (int i = 0; i < assignments.length; i++) {
      if (assignments[i].vehicleId == vehicleId && assignments[i].active) {
        final old = assignments[i];
        assignments[i] = DriverAssignmentEntity(
          id: old.id,
          driverId: old.driverId,
          driverName: old.driverName,
          vehicleId: old.vehicleId,
          startDate: old.startDate,
          endDate: '2026-12-20',
          active: false,
        );
      }
    }
  }

  @override
  Future<DriverAssignmentEntity?> getCurrentAssignment(int vehicleId) async {
    for (final a in assignments) {
      if (a.vehicleId == vehicleId && a.active) return a;
    }
    return null;
  }

  @override
  Future<List<DriverAssignmentEntity>> getAssignmentHistory(
          int vehicleId) async =>
      assignments.where((a) => a.vehicleId == vehicleId).toList();
}

void main() {
  group('Assignment 2 DTO Parsing Tests', () {
    test('DashboardSummaryModel parses backend JSON including maps', () {
      final model = DashboardSummaryModel.fromJson({
        'totalVehicles': 21,
        'activeVehicles': 5,
        'inactiveVehicles': 2,
        'maintenanceVehicles': 3,
        'availableVehicles': 11,
        'totalDocuments': 8,
        'expiredDocuments': 1,
        'expiringSoonDocuments': 2,
        'noExpiryDateDocuments': 1,
        'validDocuments': 4,
        'documentExpiryWarningDays': 30,
        'totalMaintenanceRecords': 4,
        'totalMaintenanceCost': 1500.75,
        'averageMaintenanceCost': 375.19,
        'maintenanceCostByType': {'OIL_CHANGE': 500, 'BRAKE_SERVICE': 1000.75},
        'monthlyMaintenanceCost': {'2026-11': 1500.75},
        'totalDrivers': 5,
        'activeDrivers': 3,
        'nonActiveDrivers': 2,
        'driversWithExpiredLicence': 1,
        'vehiclesWithAssignedDriver': 2,
        'asOfDate': '2026-12-20',
      });
      final entity = model.toEntity();
      expect(entity.totalVehicles, 21);
      expect(entity.maintenanceVehicles, 3);
      expect(entity.expiredDocuments, 1);
      expect(entity.totalMaintenanceCost, 1500.75);
      expect(entity.maintenanceCostByType['BRAKE_SERVICE'], 1000.75);
      expect(entity.asOfDate, '2026-12-20');
    });

    test('VehicleDocumentModel parses backend fields and expiry status', () {
      final model = VehicleDocumentModel.fromJson({
        'id': 5,
        'vehicleId': 1,
        'vehicleNumber': 'DHA-METRO-GA-11-1001',
        'documentType': 'INSURANCE',
        'originalFilename': 'insurance.pdf',
        'storageReference': 'abc.pdf',
        'contentType': 'application/pdf',
        'fileSize': 245760,
        'issueDate': '2026-01-01',
        'expiryDate': '2027-01-01',
        'expiryStatus': 'EXPIRING_SOON',
        'daysUntilExpiry': 12,
        'expiryWarningDays': 30,
        'status': 'ACTIVE',
        'uploadedBy': 'user@stark.com',
        'uploadedAt': '2026-12-01T10:00:00',
      });
      final entity = model.toEntity();
      expect(entity.documentType, 'INSURANCE');
      expect(entity.expiryStatus, 'EXPIRING_SOON');
      expect(entity.daysUntilExpiry, 12);
      expect(entity.fileSize, 245760);
    });

    test('MaintenanceHistoryModel parses summary and paginated records', () {
      final model = MaintenanceHistoryModel.fromJson({
        'vehicleId': 1,
        'vehicleNumber': 'DHA-METRO-GA-11-1001',
        'records': {
          'content': [
            {
              'id': 1,
              'vehicleId': 1,
              'vehicleNumber': 'DHA-METRO-GA-11-1001',
              'serviceDate': '2026-11-02',
              'maintenanceType': 'OIL_CHANGE',
              'cost': 125.5,
              'workshop': 'Stark Auto Care',
              'description': 'Oil and filter',
            }
          ],
          'pageNumber': 0,
          'pageSize': 10,
          'totalElements': 1,
          'totalPages': 1,
          'last': true,
          'hasNext': false,
        },
        'totalRecords': 1,
        'totalCost': 125.5,
        'averageCost': 125.5,
        'earliestServiceDate': '2026-11-02',
        'latestServiceDate': '2026-11-02',
        'costByType': {'OIL_CHANGE': 125.5},
      });
      final entity = model.toEntity();
      expect(entity.totalRecords, 1);
      expect(entity.totalCost, 125.5);
      expect(entity.records.content.first.workshop, 'Stark Auto Care');
      expect(entity.costByType['OIL_CHANGE'], 125.5);
    });

    test('DriverModel and DriverAssignmentModel parse backend JSON', () {
      final driver = DriverModel.fromJson({
        'id': 2,
        'fullName': 'Rahim Uddin',
        'phoneNumber': '+8801711000100',
        'email': 'rahim@example.com',
        'licenceNumber': 'DL-DHA-2026-0001',
        'licenceExpiryDate': '2028-12-31',
        'licenceExpired': false,
        'address': 'Dhaka',
        'status': 'ACTIVE',
      }).toEntity();
      expect(driver.fullName, 'Rahim Uddin');
      expect(driver.status, 'ACTIVE');
      expect(driver.licenceExpired, isFalse);

      final assignment = DriverAssignmentModel.fromJson({
        'id': 1,
        'driverId': 2,
        'driverName': 'Rahim Uddin',
        'driverPhone': '+8801711000100',
        'licenceNumber': 'DL-DHA-2026-0001',
        'vehicleId': 1,
        'vehicleNumber': 'DHA-METRO-GA-11-1001',
        'startDate': '2026-12-20',
        'endDate': null,
        'active': true,
      }).toEntity();
      expect(assignment.driverId, 2);
      expect(assignment.active, isTrue);
    });

    test('MaintenanceType parses all backend enum values', () {
      for (final type in MaintenanceType.values) {
        expect(MaintenanceType.fromString(type.name), type);
      }
    });
  });

  group('Document Upload Client-Side Validation Tests', () {
    PickedFileData file(String name, int size, {String mime = 'application/pdf'}) {
      return PickedFileData(
        name: name,
        bytes: Uint8List(size),
        mimeType: mime,
        size: size,
      );
    }

    test('accepts supported file types within size limit', () {
      expect(validatePickedFile(file('registration.pdf', 1024)), isNull);
      expect(validatePickedFile(file('photo.jpg', 2048, mime: 'image/jpeg')),
          isNull);
      expect(validatePickedFile(file('photo.png', 2048, mime: 'image/png')),
          isNull);
    });

    test('rejects unsupported, empty, oversized or missing files', () {
      expect(validatePickedFile(null), 'Please select a document file.');
      expect(validatePickedFile(file('notes.txt', 100)), contains('Unsupported'));
      expect(validatePickedFile(file('empty.pdf', 0)),
          'Selected file is empty.');
      expect(validatePickedFile(file('huge.pdf', 11 * 1024 * 1024)),
          contains('10 MB'));
    });

    test('detectDocumentMimeType resolves extension mime types', () {
      expect(detectDocumentMimeType(file('a.pdf', 10)), 'application/pdf');
      expect(detectDocumentMimeType(file('a.JPG', 10)), 'image/jpeg');
      expect(detectDocumentMimeType(file('a.png', 10)), 'image/png');
    });
  });

  group('Dio Error Mapping Tests', () {
    RequestOptions req() => RequestOptions(path: '/vehicles');

    test('maps timeout and connection errors to NetworkException', () {
      final timeout = DioException(
        requestOptions: req(),
        type: DioExceptionType.connectionTimeout,
      );
      final mapped = handleDioError(timeout);
      expect(mapped, isA<NetworkException>());
      expect(mapped.message.toLowerCase(), contains('timed out'));

      final connection = DioException(
        requestOptions: req(),
        type: DioExceptionType.connectionError,
      );
      expect(handleDioError(connection), isA<NetworkException>());
    });

    test('maps validation, conflict, unauthorized and not found responses', () {
      DioException withStatus(int status, Map<String, dynamic> body) =>
          DioException(
            requestOptions: req(),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: req(),
              statusCode: status,
              data: body,
            ),
          );

      final validation = handleDioError(withStatus(400, {
        'status': 400,
        'message': 'Validation failed',
        'validationErrors': {'cost': 'Cost must not be negative'},
      }));
      expect(validation, isA<ValidationException>());
      expect((validation as ValidationException).errors['cost'],
          'Cost must not be negative');

      final conflict = handleDioError(
          withStatus(409, {'status': 409, 'message': 'Conflict'}));
      expect(conflict, isA<ConflictException>());

      final unauthorized = handleDioError(
          withStatus(401, {'status': 401, 'message': 'Invalid token'}));
      expect(unauthorized, isA<UnauthorizedException>());

      final notFound = handleDioError(
          withStatus(404, {'status': 404, 'message': 'Vehicle not found'}));
      expect(notFound, isA<NotFoundException>());
    });
  });

  group('Maintenance Notifier Tests', () {
    test('creates, updates, filters, paginates and deletes records', () async {
      final fakeRepo = _FakeMaintenanceRepository();
      final container = ProviderContainer(overrides: [
        maintenanceRepositoryProvider.overrideWithValue(fakeRepo),
      ]);
      addTearDown(container.dispose);
      final sub = container.listen(maintenanceHistoryProvider(1), (_, _) {});
      addTearDown(sub.close);

      final notifier = container.read(maintenanceHistoryProvider(1).notifier);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(container.read(maintenanceHistoryProvider(1)).totalElements, 0);

      final err = await notifier.createRecord(
        serviceDate: '2026-11-01',
        maintenanceType: 'OIL_CHANGE',
        cost: 125.50,
        workshop: 'Stark Auto Care',
        description: 'Oil and filter',
      );
      expect(err, isNull);
      await notifier.createRecord(
        serviceDate: '2026-12-01',
        maintenanceType: 'BRAKE_SERVICE',
        cost: 300.25,
        workshop: 'Brake Pro',
      );

      var state = container.read(maintenanceHistoryProvider(1));
      expect(state.totalElements, 2);
      expect(state.history?.totalCost, 425.75);
      expect(state.records.length, 2);

      // Filter by type
      notifier.setMaintenanceTypeFilter('BRAKE_SERVICE');
      await Future<void>.delayed(const Duration(milliseconds: 30));
      state = container.read(maintenanceHistoryProvider(1));
      expect(state.totalElements, 1);
      expect(state.records.first.maintenanceType, 'BRAKE_SERVICE');

      // Update record
      final updateErr = await notifier.updateRecord(
        maintenanceId: 1,
        serviceDate: '2026-11-02',
        maintenanceType: 'OIL_CHANGE',
        cost: 150,
        workshop: 'Updated Care',
      );
      expect(updateErr, isNull);

      // Delete record
      final deleteErr = await notifier.deleteRecord(2);
      expect(deleteErr, isNull);
      expect(fakeRepo.records.length, 1);
    });
  });

  group('Driver and Assignment Notifier Tests', () {
    test('driver list searches, filters, and driver CRUD works', () async {
      final fakeRepo = _FakeDriverRepository();
      final container = ProviderContainer(overrides: [
        driverRepositoryProvider.overrideWithValue(fakeRepo),
      ]);
      addTearDown(container.dispose);

      final listNotifier = container.read(driverListProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(container.read(driverListProvider).drivers, isEmpty);

      final form = container.read(driverFormNotifierProvider.notifier);
      final err = await form.createDriver(
        fullName: 'Rahim Uddin',
        phoneNumber: '+8801711000100',
        email: 'rahim@example.com',
        licenceNumber: 'DL-DHA-2026-0001',
        licenceExpiryDate: '2028-12-31',
        address: 'Dhaka',
        status: 'ACTIVE',
      );
      expect(err, isNull);

      await form.createDriver(
        fullName: 'Karim Ahmed',
        phoneNumber: '+8801711000200',
        email: 'karim@example.com',
        licenceNumber: 'DL-DHA-2026-0002',
        licenceExpiryDate: '2028-12-31',
        status: 'INACTIVE',
      );

      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(container.read(driverListProvider).totalElements, 2);

      listNotifier.setStatusFilter('ACTIVE');
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(container.read(driverListProvider).totalElements, 1);

      listNotifier.onSearchChanged('karim');
      await Future<void>.delayed(const Duration(milliseconds: 520));
      expect(container.read(driverListProvider).searchQuery, 'karim');
    });

    test('vehicle assignment supports assign, change, and remove', () async {
      final fakeRepo = _FakeDriverRepository();
      await fakeRepo.createDriver(
        fullName: 'Rahim Uddin',
        phoneNumber: '+8801711000100',
        email: 'rahim@example.com',
        licenceNumber: 'DL-DHA-2026-0001',
        licenceExpiryDate: '2028-12-31',
        status: 'ACTIVE',
      );
      await fakeRepo.createDriver(
        fullName: 'Karim Ahmed',
        phoneNumber: '+8801711000200',
        email: 'karim@example.com',
        licenceNumber: 'DL-DHA-2026-0002',
        licenceExpiryDate: '2028-12-31',
        status: 'ACTIVE',
      );

      final container = ProviderContainer(overrides: [
        driverRepositoryProvider.overrideWithValue(fakeRepo),
      ]);
      addTearDown(container.dispose);
      final sub = container.listen(vehicleAssignmentProvider(1), (_, _) {});
      addTearDown(sub.close);

      final notifier =
          container.read(vehicleAssignmentProvider(1).notifier);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(container.read(vehicleAssignmentProvider(1)).currentAssignment,
          isNull);

      // Assign
      expect(
        await notifier.assignOrChange(driverId: 1, isChange: false),
        isNull,
      );
      var state = container.read(vehicleAssignmentProvider(1));
      expect(state.currentAssignment?.driverId, 1);
      expect(state.currentAssignment?.driverName, 'Rahim Uddin');
      expect(state.history.length, 1);

      // Change
      expect(
        await notifier.assignOrChange(driverId: 2, isChange: true),
        isNull,
      );
      state = container.read(vehicleAssignmentProvider(1));
      expect(state.currentAssignment?.driverId, 2);
      expect(state.history.length, 2);

      // Remove
      expect(await notifier.removeAssignment(), isNull);
      state = container.read(vehicleAssignmentProvider(1));
      expect(state.currentAssignment, isNull);
      expect(state.history.every((h) => !h.active), isTrue);

      // Assignable drivers only active
      final eligible = await notifier.loadAssignableDrivers();
      expect(eligible.length, 2);
    });
  });
}
