// ignore_for_file: constant_identifier_names

/// Backend `DriverStatus` enum.
enum DriverStatus {
  ACTIVE,
  INACTIVE,
  SUSPENDED;

  String get displayName {
    switch (this) {
      case DriverStatus.ACTIVE:
        return 'Active';
      case DriverStatus.INACTIVE:
        return 'Inactive';
      case DriverStatus.SUSPENDED:
        return 'Suspended';
    }
  }

  static DriverStatus? fromString(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final clean = value.trim().toUpperCase();
    for (final s in DriverStatus.values) {
      if (s.name == clean) return s;
    }
    return null;
  }
}
