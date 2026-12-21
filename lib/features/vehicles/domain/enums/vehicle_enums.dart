// ignore_for_file: constant_identifier_names, dangling_library_doc_comments

/// Exact enums strictly matching the Assignment 2 Spring Boot backend contract.

enum VehicleType {
  CAR,
  SUV,
  MICROBUS,
  VAN,
  TRUCK,
  PICKUP,
  BUS,
  MOTORCYCLE;

  String get displayName {
    switch (this) {
      case VehicleType.CAR:
        return 'Car';
      case VehicleType.SUV:
        return 'SUV';
      case VehicleType.MICROBUS:
        return 'Microbus';
      case VehicleType.VAN:
        return 'Van';
      case VehicleType.TRUCK:
        return 'Truck';
      case VehicleType.PICKUP:
        return 'Pickup';
      case VehicleType.BUS:
        return 'Bus';
      case VehicleType.MOTORCYCLE:
        return 'Motorcycle';
    }
  }

  static VehicleType? fromString(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final clean = value.trim().toUpperCase().replaceAll('-', '_').replaceAll(' ', '_');
    for (final v in VehicleType.values) {
      if (v.name == clean) return v;
    }
    return null;
  }
}

enum FuelType {
  OCTANE,
  PETROL,
  DIESEL,
  CNG,
  LPG,
  HYBRID,
  ELECTRIC;

  String get displayName {
    switch (this) {
      case FuelType.OCTANE:
        return 'Octane';
      case FuelType.PETROL:
        return 'Petrol';
      case FuelType.DIESEL:
        return 'Diesel';
      case FuelType.CNG:
        return 'CNG';
      case FuelType.LPG:
        return 'LPG';
      case FuelType.HYBRID:
        return 'Hybrid';
      case FuelType.ELECTRIC:
        return 'Electric';
    }
  }

  static FuelType? fromString(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final clean = value.trim().toUpperCase();
    for (final f in FuelType.values) {
      if (f.name == clean) return f;
    }
    return null;
  }
}

enum VehicleStatus {
  AVAILABLE,
  ACTIVE,
  INACTIVE,
  MAINTENANCE;

  String get displayName {
    switch (this) {
      case VehicleStatus.AVAILABLE:
        return 'Available';
      case VehicleStatus.ACTIVE:
        return 'Active';
      case VehicleStatus.INACTIVE:
        return 'Inactive';
      case VehicleStatus.MAINTENANCE:
        return 'Maintenance';
    }
  }

  /// Value sent to the backend status endpoint. The backend accepts all of
  /// these (case-insensitive), mapping `MAINTENANCE` to the stored `Maintence`.
  String get apiValue => name;

  /// Parses backend status strings including legacy or mixed-case variants.
  static VehicleStatus? fromString(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final clean = value.trim().toUpperCase();
    switch (clean) {
      case 'AVAILABLE':
        return VehicleStatus.AVAILABLE;
      case 'ACTIVE':
      case 'IN_USE':
        return VehicleStatus.ACTIVE;
      case 'INACTIVE':
        return VehicleStatus.INACTIVE;
      case 'MAINTENANCE':
      case 'MAINTENCE':
        return VehicleStatus.MAINTENANCE;
      default:
        return null;
    }
  }

  /// Allowed status transitions exposed in the UI.
  /// `Available` (legacy) may transition to any operational state, and any
  /// operational state may return to `Available`.
  List<VehicleStatus> get allowedTransitions {
    switch (this) {
      case VehicleStatus.AVAILABLE:
        return const [
          VehicleStatus.ACTIVE,
          VehicleStatus.INACTIVE,
          VehicleStatus.MAINTENANCE,
        ];
      case VehicleStatus.ACTIVE:
        return const [
          VehicleStatus.AVAILABLE,
          VehicleStatus.INACTIVE,
          VehicleStatus.MAINTENANCE,
        ];
      case VehicleStatus.MAINTENANCE:
        return const [
          VehicleStatus.AVAILABLE,
          VehicleStatus.ACTIVE,
          VehicleStatus.INACTIVE,
        ];
      case VehicleStatus.INACTIVE:
        return const [VehicleStatus.AVAILABLE, VehicleStatus.ACTIVE];
    }
  }
}
