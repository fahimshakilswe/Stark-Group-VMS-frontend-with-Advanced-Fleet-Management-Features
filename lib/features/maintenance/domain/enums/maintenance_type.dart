// ignore_for_file: constant_identifier_names

/// Backend `MaintenanceType` enum.
enum MaintenanceType {
  OIL_CHANGE,
  TIRE_ROTATION,
  BRAKE_SERVICE,
  ENGINE_REPAIR,
  TRANSMISSION,
  BATTERY,
  INSPECTION,
  BODY_REPAIR,
  AC_SERVICE,
  OTHER;

  String get displayName {
    switch (this) {
      case MaintenanceType.OIL_CHANGE:
        return 'Oil Change';
      case MaintenanceType.TIRE_ROTATION:
        return 'Tire Rotation';
      case MaintenanceType.BRAKE_SERVICE:
        return 'Brake Service';
      case MaintenanceType.ENGINE_REPAIR:
        return 'Engine Repair';
      case MaintenanceType.TRANSMISSION:
        return 'Transmission';
      case MaintenanceType.BATTERY:
        return 'Battery';
      case MaintenanceType.INSPECTION:
        return 'Inspection';
      case MaintenanceType.BODY_REPAIR:
        return 'Body Repair';
      case MaintenanceType.AC_SERVICE:
        return 'AC Service';
      case MaintenanceType.OTHER:
        return 'Other';
    }
  }

  static MaintenanceType? fromString(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final clean = value.trim().toUpperCase().replaceAll(' ', '_').replaceAll('-', '_');
    for (final t in MaintenanceType.values) {
      if (t.name == clean) return t;
    }
    return null;
  }
}
