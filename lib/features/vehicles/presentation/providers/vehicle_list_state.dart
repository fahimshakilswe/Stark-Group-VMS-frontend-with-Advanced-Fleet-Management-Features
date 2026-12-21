import 'package:stark_vms_frontend/features/vehicles/domain/entities/vehicle_entity.dart';

class VehicleListState {
  static const int defaultPageSize = 10;
  static const List<int> pageSizeOptions = [5, 10, 20, 50];

  final List<VehicleEntity> vehicles;
  final int currentPage;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool isLast;
  final bool isLoading;
  final bool hasLoadedOnce;
  final String? errorMessage;

  // Active server-side search & filter parameters
  final String searchQuery;
  final String? statusFilter;
  final String? vehicleTypeFilter;
  final String? fuelTypeFilter;
  final String? brandFilter;
  final String? modelFilter;
  final String? colorFilter;
  final String? driverPhoneFilter;
  final int? minYearFilter;
  final int? maxYearFilter;
  final String sortBy;
  final String sortDir;

  const VehicleListState({
    this.vehicles = const [],
    this.currentPage = 0,
    this.pageSize = defaultPageSize,
    this.totalElements = 0,
    this.totalPages = 0,
    this.isLast = true,
    this.isLoading = false,
    this.hasLoadedOnce = false,
    this.errorMessage,
    this.searchQuery = '',
    this.statusFilter,
    this.vehicleTypeFilter,
    this.fuelTypeFilter,
    this.brandFilter,
    this.modelFilter,
    this.colorFilter,
    this.driverPhoneFilter,
    this.minYearFilter,
    this.maxYearFilter,
    this.sortBy = 'createdAt',
    this.sortDir = 'desc',
  });

  bool get isInitialLoading => isLoading && !hasLoadedOnce;
  bool get isPageLoading => isLoading && hasLoadedOnce;

  bool get hasActiveFilters =>
      searchQuery.isNotEmpty ||
      statusFilter != null ||
      vehicleTypeFilter != null ||
      fuelTypeFilter != null ||
      brandFilter != null ||
      modelFilter != null ||
      colorFilter != null ||
      driverPhoneFilter != null ||
      minYearFilter != null ||
      maxYearFilter != null;

  int get startItem =>
      (totalElements == 0 || vehicles.isEmpty) ? 0 : (currentPage * pageSize) + 1;

  int get endItem => (totalElements == 0 || vehicles.isEmpty)
      ? 0
      : (currentPage * pageSize) + vehicles.length;

  int get displayPage => currentPage + 1;
  int get displayTotalPages => totalPages > 0 ? totalPages : 1;

  bool get canGoPrevious => !isLoading && currentPage > 0;
  bool get canGoNext =>
      !isLoading && !isLast && (currentPage + 1 < totalPages);

  VehicleListState copyWith({
    List<VehicleEntity>? vehicles,
    int? currentPage,
    int? pageSize,
    int? totalElements,
    int? totalPages,
    bool? isLast,
    bool? isLoading,
    bool? hasLoadedOnce,
    String? errorMessage,
    bool clearError = false,
    String? searchQuery,
    String? Function()? statusFilter,
    String? Function()? vehicleTypeFilter,
    String? Function()? fuelTypeFilter,
    String? Function()? brandFilter,
    String? Function()? modelFilter,
    String? Function()? colorFilter,
    String? Function()? driverPhoneFilter,
    int? Function()? minYearFilter,
    int? Function()? maxYearFilter,
    String? sortBy,
    String? sortDir,
  }) {
    return VehicleListState(
      vehicles: vehicles ?? this.vehicles,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      isLast: isLast ?? this.isLast,
      isLoading: isLoading ?? this.isLoading,
      hasLoadedOnce: hasLoadedOnce ?? this.hasLoadedOnce,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter != null ? statusFilter() : this.statusFilter,
      vehicleTypeFilter: vehicleTypeFilter != null
          ? vehicleTypeFilter()
          : this.vehicleTypeFilter,
      fuelTypeFilter:
          fuelTypeFilter != null ? fuelTypeFilter() : this.fuelTypeFilter,
      brandFilter: brandFilter != null ? brandFilter() : this.brandFilter,
      modelFilter: modelFilter != null ? modelFilter() : this.modelFilter,
      colorFilter: colorFilter != null ? colorFilter() : this.colorFilter,
      driverPhoneFilter: driverPhoneFilter != null
          ? driverPhoneFilter()
          : this.driverPhoneFilter,
      minYearFilter:
          minYearFilter != null ? minYearFilter() : this.minYearFilter,
      maxYearFilter:
          maxYearFilter != null ? maxYearFilter() : this.maxYearFilter,
      sortBy: sortBy ?? this.sortBy,
      sortDir: sortDir ?? this.sortDir,
    );
  }
}
