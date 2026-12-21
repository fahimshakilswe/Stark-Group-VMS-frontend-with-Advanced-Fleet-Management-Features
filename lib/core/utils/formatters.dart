import 'package:intl/intl.dart';

/// Shared formatting helpers for dates, file sizes and monetary values.
class Formatters {
  Formatters._();

  static final DateFormat _apiDate = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayDate = DateFormat('dd MMM yyyy');
  static final DateFormat _displayDateTime = DateFormat('dd MMM yyyy, HH:mm');
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'BDT ',
    decimalDigits: 2,
  );
  static final NumberFormat _decimal = NumberFormat('#,##0.00');

  /// Parses an ISO date / datetime string safely.
  static DateTime? tryParseDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim());
  }

  /// Formats a DateTime as the backend `yyyy-MM-dd` date string.
  static String formatApiDate(DateTime date) =>
      _apiDate.format(DateTime(date.year, date.month, date.day));

  /// Formats a date string or DateTime for human display (e.g. `20 Dec 2026`).
  static String formatDisplayDate(String? raw) {
    final parsed = tryParseDate(raw);
    if (parsed == null) return '—';
    return _displayDate.format(parsed);
  }

  static String formatDisplayDateValue(DateTime? date) {
    if (date == null) return '—';
    return _displayDate.format(date);
  }

  /// Formats a timestamp string for human display (e.g. `20 Dec 2026, 14:30`).
  static String formatDisplayDateTime(String? raw) {
    final parsed = tryParseDate(raw);
    if (parsed == null) return '—';
    return _displayDateTime.format(parsed);
  }

  /// Formats a currency amount (total maintenance cost etc.).
  static String formatCurrency(num? amount) {
    if (amount == null) return 'BDT 0.00';
    return _currency.format(amount);
  }

  /// Formats a numeric amount with 2 decimal places and grouping.
  static String formatAmount(num? amount) {
    if (amount == null) return '0.00';
    return _decimal.format(amount);
  }

  /// Formats a byte count into a readable file size string.
  static String formatFileSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '0 B';
    const units = ['B', 'KB', 'MB', 'GB'];
    double size = bytes.toDouble();
    int unitIndex = 0;
    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }
    final decimals = unitIndex == 0 ? 0 : 1;
    return '${size.toStringAsFixed(decimals)} ${units[unitIndex]}';
  }

  /// Returns a human readable relative label for days until expiry using the
  /// backend-provided value without re-computing expiry status.
  static String formatDaysUntilExpiry(int? days) {
    if (days == null) return 'No expiry date';
    if (days < 0) {
      final abs = days.abs();
      return 'Expired ${abs == 1 ? '1 day' : '$abs days'} ago';
    }
    if (days == 0) return 'Expires today';
    return 'Expires in $days ${days == 1 ? 'day' : 'days'}';
  }
}
