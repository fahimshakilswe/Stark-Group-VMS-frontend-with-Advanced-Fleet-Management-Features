class ApiConstants {
  ApiConstants._();

  // Authentication endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';

  // Dashboard endpoints
  static const String dashboardSummary = '/dashboard/summary';

  // Vehicle endpoints
  static const String vehicles = '/vehicles';
  static String vehicleById(int id) => '/vehicles/$id';
  static String vehicleStatus(int id) => '/vehicles/$id/status';

  // Vehicle document endpoints
  static String vehicleDocuments(int vehicleId) =>
      '/vehicles/$vehicleId/documents';
  static String vehicleDocumentById(int vehicleId, int documentId) =>
      '/vehicles/$vehicleId/documents/$documentId';
  static String vehicleDocumentDownload(int vehicleId, int documentId) =>
      '/vehicles/$vehicleId/documents/$documentId/download';
  static String vehicleDocumentExpirySummary(int vehicleId) =>
      '/vehicles/$vehicleId/documents/expiry-summary';

  // Global document & expiry tracking endpoints
  static const String documents = '/documents';
  static const String expiredDocuments = '/documents/expired';
  static const String expiringSoonDocuments = '/documents/expiring-soon';
  static const String documentExpirySummary = '/documents/expiry-summary';

  // Vehicle maintenance endpoints
  static String vehicleMaintenance(int vehicleId) =>
      '/vehicles/$vehicleId/maintenance';
  static String vehicleMaintenanceById(int vehicleId, int maintenanceId) =>
      '/vehicles/$vehicleId/maintenance/$maintenanceId';
  static String vehicleMaintenanceHistory(int vehicleId) =>
      '/vehicles/$vehicleId/maintenance/history';

  // Driver endpoints
  static const String drivers = '/drivers';
  static String driverById(int id) => '/drivers/$id';
  static String driverVehicles(int driverId) => '/drivers/$driverId/vehicles';

  // Driver-vehicle assignment endpoints
  static String vehicleDriverAssignment(int vehicleId) =>
      '/vehicles/$vehicleId/driver-assignment';
  static String vehicleDriverAssignmentHistory(int vehicleId) =>
      '/vehicles/$vehicleId/driver-assignment/history';

  // HTTP Headers
  static const String authorizationHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer ';
  static const String contentTypeHeader = 'Content-Type';
  static const String applicationJson = 'application/json';
  static const String contentDispositionHeader = 'content-disposition';
}
