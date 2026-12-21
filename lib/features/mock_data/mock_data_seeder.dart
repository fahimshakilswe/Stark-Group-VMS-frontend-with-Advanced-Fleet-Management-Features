import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/utils/formatters.dart';
import 'package:stark_vms_frontend/features/documents/domain/enums/document_enums.dart';
import 'package:stark_vms_frontend/features/documents/domain/repositories/document_repository.dart';
import 'package:stark_vms_frontend/features/documents/presentation/providers/document_providers.dart';
import 'package:stark_vms_frontend/features/drivers/domain/entities/driver_entity.dart';
import 'package:stark_vms_frontend/features/drivers/domain/repositories/driver_repository.dart';
import 'package:stark_vms_frontend/features/drivers/presentation/providers/driver_providers.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/enums/maintenance_type.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/repositories/maintenance_repository.dart';
import 'package:stark_vms_frontend/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/entities/vehicle_entity.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/repositories/vehicle_repository.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/providers/vehicle_providers.dart';

final mockDataSeederProvider = Provider<MockDataSeeder>((ref) {
  return MockDataSeeder(
    vehicleRepository: ref.watch(vehicleRepositoryProvider),
    driverRepository: ref.watch(driverRepositoryProvider),
    documentRepository: ref.watch(documentRepositoryProvider),
    maintenanceRepository: ref.watch(maintenanceRepositoryProvider),
  );
});

/// Generates and persists realistic demo data through the real backend APIs.
///
/// - Drivers are derived from the driver names already stored on vehicle records
///   (using the vehicle's existing driver name and phone number) with generated
///   licence, email and address details.
/// - Vehicle documents and maintenance history are created per vehicle when the
///   backend currently has none, so backend-computed expiry statuses and
///   paginated history display realistic data.
class MockDataSeeder {
  final VehicleRepository vehicleRepository;
  final DriverRepository driverRepository;
  final DocumentRepository documentRepository;
  final MaintenanceRepository maintenanceRepository;

  MockDataSeeder({
    required this.vehicleRepository,
    required this.driverRepository,
    required this.documentRepository,
    required this.maintenanceRepository,
  });

  /// Compatibility reference kept so static analysis documents the PDF payload
  /// used for mock document uploads (backend validates magic bytes).
  static Uint8List get mockPdfBytes => _mockPdfBytes;

  static final Uint8List _mockPdfBytes = Uint8List.fromList(
    utf8.encode(
      '%PDF-1.4\n'
      '1 0 obj\n'
      '<< /Type /Catalog /Pages 2 0 R >>\n'
      'endobj\n'
      '2 0 obj\n'
      '<< /Type /Pages /Kids [] /Count 0 >>\n'
      'endobj\n'
      'trailer\n'
      '<< /Root 1 0 R >>\n'
      '%%EOF\n',
    ),
  );

  static const List<String> _mockAddresses = [
    'Dhanmondi, Dhaka',
    'Gulshan 2, Dhaka',
    'Banani, Dhaka',
    'Uttara Sector 7, Dhaka',
    'Mirpur DOHS, Dhaka',
    'Agrabad, Chattogram',
    'Zindabazar, Sylhet',
    'Shaheb Bazar, Rajshahi',
  ];

  Future<int>? _driversFuture;
  final Set<int> _documentsAttempted = {};
  final Set<int> _documentsInProgress = {};
  final Set<int> _maintenanceAttempted = {};
  final Set<int> _maintenanceInProgress = {};

  String _slugify(String name) {
    final cleaned = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '.')
        .replaceAll(RegExp(r'^\.+|\.+$'), '');
    return cleaned.isEmpty ? 'driver' : cleaned;
  }

  /// Creates driver records from the existing vehicle driver names when the
  /// driver master does not already contain them. Safe to call repeatedly.
  Future<int> ensureMockDrivers() {
    final pending = _driversFuture;
    if (pending != null) return pending;
    final future = _doEnsureMockDrivers().catchError((Object _) {
      _driversFuture = null;
      return 0;
    });
    _driversFuture = future;
    return future;
  }

  Future<int> _doEnsureMockDrivers() async {
    final existingDrivers = <DriverEntity>[];
    int page = 0;
    while (true) {
      final p = await driverRepository.getDrivers(page: page, size: 100);
      existingDrivers.addAll(p.content);
      if (p.isLast || p.content.isEmpty) break;
      page++;
    }

    final vehicles = <VehicleEntity>[];
    page = 0;
    while (true) {
      final p = await vehicleRepository.getVehicles(page: page, size: 100);
      vehicles.addAll(p.vehicles);
      if (p.isLast || p.vehicles.isEmpty) break;
      page++;
    }

    final seenNames = <String>{
      ...existingDrivers.map((d) => d.fullName.trim().toLowerCase()),
    };
    final seenPhones = <String>{
      ...existingDrivers.map((d) => d.phoneNumber.trim()),
    };
    final seenEmails = <String>{
      ...existingDrivers.map((d) => d.email.trim().toLowerCase()),
    };
    final seenLicences = <String>{
      ...existingDrivers.map((d) => d.licenceNumber.trim().toLowerCase()),
    };

    int nextIndex = existingDrivers.length + 1;
    int created = 0;

    for (final vehicle in vehicles) {
      final name = vehicle.driverName?.trim() ?? '';
      final rawPhone = vehicle.driverPhone?.trim() ?? '';
      if (name.isEmpty) continue;
      final nameKey = name.toLowerCase();
      if (seenNames.contains(nameKey)) continue;
      if (rawPhone.isNotEmpty && seenPhones.contains(rawPhone)) continue;

      final slug = _slugify(name);
      var email = '$slug@stark.com';
      int emailSuffix = 1;
      while (seenEmails.contains(email.toLowerCase())) {
        email = '$slug$emailSuffix@stark.com';
        emailSuffix++;
      }

      var licence = 'DL-DHA-2026-${nextIndex.toString().padLeft(4, '0')}';
      while (seenLicences.contains(licence.toLowerCase())) {
        nextIndex++;
        licence = 'DL-DHA-2026-${nextIndex.toString().padLeft(4, '0')}';
      }

      final phone = rawPhone.isNotEmpty
          ? rawPhone
          : '+88017110${nextIndex.toString().padLeft(6, '0')}';
      if (seenPhones.contains(phone)) continue;

      final expiry =
          DateTime.now().add(Duration(days: 730 + (nextIndex % 5) * 30));

      try {
        await driverRepository.createDriver(
          fullName: name,
          phoneNumber: phone,
          email: email,
          licenceNumber: licence,
          licenceExpiryDate: Formatters.formatApiDate(expiry),
          address: _mockAddresses[nextIndex % _mockAddresses.length],
          status: 'ACTIVE',
        );
        created++;
        seenNames.add(nameKey);
        seenPhones.add(phone);
        seenEmails.add(email.toLowerCase());
        seenLicences.add(licence.toLowerCase());
        nextIndex++;
      } catch (_) {
        // Skip drivers that conflict with existing backend data.
      }
    }
    return created;
  }

  /// Creates realistic mock documents for a vehicle if none exist yet.
  Future<int> ensureMockDocumentsForVehicle(int vehicleId) async {
    if (_documentsAttempted.contains(vehicleId) ||
        _documentsInProgress.contains(vehicleId)) {
      return 0;
    }
    _documentsInProgress.add(vehicleId);
    try {
      final existing = await documentRepository.getVehicleDocuments(
        vehicleId,
        page: 0,
        size: 1,
      );
      if (existing.totalElements > 0) {
        _documentsAttempted.add(vehicleId);
        return 0;
      }

      final now = DateTime.now();
      final specs = <({
        DocumentType type,
        String filename,
        DateTime issueDate,
        DateTime? expiryDate,
      })>[
        (
          type: DocumentType.REGISTRATION,
          filename: 'registration_certificate.pdf',
          issueDate: now.subtract(const Duration(days: 300)),
          expiryDate: now.add(const Duration(days: 65)),
        ),
        (
          type: DocumentType.INSURANCE,
          filename: 'insurance_policy.pdf',
          issueDate: now.subtract(const Duration(days: 350)),
          expiryDate: now.add(const Duration(days: 18)),
        ),
        (
          type: DocumentType.FITNESS_CERTIFICATE,
          filename: 'fitness_certificate.pdf',
          issueDate: now.subtract(const Duration(days: 400)),
          expiryDate: now.subtract(const Duration(days: 12)),
        ),
        (
          type: DocumentType.TAX_TOKEN,
          filename: 'tax_token.pdf',
          issueDate: now.subtract(const Duration(days: 30)),
          expiryDate: null,
        ),
      ];

      int created = 0;
      for (final spec in specs) {
        try {
          await documentRepository.uploadDocument(
            vehicleId: vehicleId,
            documentType: spec.type.name,
            issueDate: Formatters.formatApiDate(spec.issueDate),
            expiryDate: spec.expiryDate != null
                ? Formatters.formatApiDate(spec.expiryDate!)
                : null,
            filename: spec.filename,
            bytes: _mockPdfBytes,
            contentType: 'application/pdf',
          );
          created++;
        } catch (_) {
          // Ignore individual upload failures and continue.
        }
      }
      _documentsAttempted.add(vehicleId);
      return created;
    } catch (_) {
      return 0;
    } finally {
      _documentsInProgress.remove(vehicleId);
    }
  }

  /// Creates realistic mock maintenance records if the vehicle has none yet.
  Future<int> ensureMockMaintenanceForVehicle(int vehicleId) async {
    if (_maintenanceAttempted.contains(vehicleId) ||
        _maintenanceInProgress.contains(vehicleId)) {
      return 0;
    }
    _maintenanceInProgress.add(vehicleId);
    try {
      final existing = await maintenanceRepository.getMaintenanceHistory(
        vehicleId,
        page: 0,
        size: 1,
      );
      if (existing.totalRecords > 0) {
        _maintenanceAttempted.add(vehicleId);
        return 0;
      }

      final now = DateTime.now();
      final specs = <({
        MaintenanceType type,
        int daysAgo,
        double cost,
        String workshop,
        String description,
      })>[
        (
          type: MaintenanceType.OIL_CHANGE,
          daysAgo: 15,
          cost: 4500.00,
          workshop: 'Stark Auto Care',
          description: 'Engine oil and oil filter replacement.',
        ),
        (
          type: MaintenanceType.BRAKE_SERVICE,
          daysAgo: 48,
          cost: 8200.50,
          workshop: 'Stark Service Center',
          description: 'Brake pad inspection, cleaning and replacement.',
        ),
        (
          type: MaintenanceType.TIRE_ROTATION,
          daysAgo: 120,
          cost: 2500.00,
          workshop: 'City Tire House',
          description: 'Tire rotation and wheel balancing.',
        ),
      ];

      int created = 0;
      for (final spec in specs) {
        try {
          await maintenanceRepository.createMaintenance(
            vehicleId: vehicleId,
            serviceDate: Formatters.formatApiDate(
              now.subtract(Duration(days: spec.daysAgo)),
            ),
            maintenanceType: spec.type.name,
            cost: spec.cost,
            workshop: spec.workshop,
            description: spec.description,
          );
          created++;
        } catch (_) {
          // Ignore individual create failures and continue.
        }
      }
      _maintenanceAttempted.add(vehicleId);
      return created;
    } catch (_) {
      return 0;
    } finally {
      _maintenanceInProgress.remove(vehicleId);
    }
  }

  /// Creates mock documents for the first few vehicles (used when the global
  /// document expiry tracking screen has no data yet).
  Future<int> ensureMockDocumentsForFirstVehicles({int limit = 5}) async {
    int created = 0;
    try {
      final page = await vehicleRepository.getVehicles(page: 0, size: limit);
      for (final vehicle in page.vehicles) {
        created += await ensureMockDocumentsForVehicle(vehicle.id);
      }
    } catch (_) {
      // Ignore errors when the backend is unreachable.
    }
    return created;
  }

  /// Creates mock maintenance history for the first few vehicles.
  Future<int> ensureMockMaintenanceForFirstVehicles({int limit = 5}) async {
    int created = 0;
    try {
      final page = await vehicleRepository.getVehicles(page: 0, size: limit);
      for (final vehicle in page.vehicles) {
        created += await ensureMockMaintenanceForVehicle(vehicle.id);
      }
    } catch (_) {
      // Ignore errors when the backend is unreachable.
    }
    return created;
  }
}
