class EnvConfig {
  EnvConfig._();

  /// Default API base URL pointing to the deployed Render Spring Boot backend.
  ///
  /// Override for local development at build or run time via:
  /// `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080/api/v1`
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue:
        'https://stark-group-vms-backend-with-advanced.onrender.com/api/v1',
  );

  /// Default connect timeout in milliseconds (90 seconds to accommodate Render
  /// free-tier cold starts, which can take 50-60+ seconds on first request).
  static const int connectTimeoutMs = 90000;

  /// Default receive timeout in milliseconds (90 seconds for Render cold starts).
  static const int receiveTimeoutMs = 90000;

  /// Default page size for pagination.
  static const int defaultPageSize = 10;

  /// Application Name.
  static const String appName = 'Stark Group VMS';
}
