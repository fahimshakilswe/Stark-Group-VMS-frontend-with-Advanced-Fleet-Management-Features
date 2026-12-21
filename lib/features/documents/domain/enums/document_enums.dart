// ignore_for_file: constant_identifier_names

/// Backend `DocumentType` enum.
enum DocumentType {
  REGISTRATION,
  TAX_TOKEN,
  INSURANCE,
  FITNESS_CERTIFICATE,
  OTHER;

  String get displayName {
    switch (this) {
      case DocumentType.REGISTRATION:
        return 'Registration Certificate';
      case DocumentType.TAX_TOKEN:
        return 'Tax Token';
      case DocumentType.INSURANCE:
        return 'Insurance';
      case DocumentType.FITNESS_CERTIFICATE:
        return 'Fitness Certificate';
      case DocumentType.OTHER:
        return 'Other';
    }
  }

  static DocumentType? fromString(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final clean = value.trim().toUpperCase();
    for (final t in DocumentType.values) {
      if (t.name == clean) return t;
    }
    return null;
  }
}

/// Backend `DocumentExpiryStatus` enum (authoritative status from backend).
enum DocumentExpiryStatus {
  VALID,
  EXPIRING_SOON,
  EXPIRED,
  NO_EXPIRY_DATE;

  String get displayName {
    switch (this) {
      case DocumentExpiryStatus.VALID:
        return 'Valid';
      case DocumentExpiryStatus.EXPIRING_SOON:
        return 'Expiring Soon';
      case DocumentExpiryStatus.EXPIRED:
        return 'Expired';
      case DocumentExpiryStatus.NO_EXPIRY_DATE:
        return 'No Expiry Date';
    }
  }

  static DocumentExpiryStatus? fromString(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final clean = value.trim().toUpperCase();
    for (final s in DocumentExpiryStatus.values) {
      if (s.name == clean) return s;
    }
    return null;
  }
}

/// Backend `DocumentStatus` enum.
enum DocumentStatus {
  ACTIVE,
  ARCHIVED;

  String get displayName {
    switch (this) {
      case DocumentStatus.ACTIVE:
        return 'Active';
      case DocumentStatus.ARCHIVED:
        return 'Archived';
    }
  }

  static DocumentStatus? fromString(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final clean = value.trim().toUpperCase();
    for (final s in DocumentStatus.values) {
      if (s.name == clean) return s;
    }
    return null;
  }
}
