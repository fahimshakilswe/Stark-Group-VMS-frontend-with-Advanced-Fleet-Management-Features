class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String vehicles = '/vehicles';
  static const String addVehicle = '/vehicles/add';
  static const String editVehicle = '/vehicles/edit/:id';
  static const String vehicleDetail = '/vehicles/:id';

  static const String documentExpiry = '/documents';

  static const String drivers = '/drivers';
  static const String addDriver = '/drivers/add';
  static const String editDriver = '/drivers/edit/:id';
  static const String driverDetail = '/drivers/:id';

  static const String maintenanceCreate = '/vehicles/:id/maintenance/add';
  static const String maintenanceEdit =
      '/vehicles/:id/maintenance/edit/:maintenanceId';

  static String editVehiclePath(int id) => '/vehicles/edit/$id';
  static String vehicleDetailPath(int id) => '/vehicles/$id';

  static String editDriverPath(int id) => '/drivers/edit/$id';
  static String driverDetailPath(int id) => '/drivers/$id';

  static String maintenanceCreatePath(int vehicleId) =>
      '/vehicles/$vehicleId/maintenance/add';
  static String maintenanceEditPath(int vehicleId, int maintenanceId) =>
      '/vehicles/$vehicleId/maintenance/edit/$maintenanceId';
}
