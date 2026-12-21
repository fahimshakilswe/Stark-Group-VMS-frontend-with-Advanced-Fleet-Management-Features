import 'package:stark_vms_frontend/features/drivers/domain/entities/driver_entity.dart';

class DriverListState {
  static const int defaultPageSize = 10;
  static const List<int> pageSizeOptions = [5, 10, 20, 50];

  final List<DriverEntity> drivers;
  final int currentPage;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool isLast;
  final bool isLoading;
  final bool hasLoadedOnce;
  final String? errorMessage;
  final String searchQuery;
  final String? statusFilter;
  final String sortBy;
  final String sortDir;

  const DriverListState({
    this.drivers = const [],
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
    this.sortBy = 'createdAt',
    this.sortDir = 'desc',
  });

  bool get isInitialLoading => isLoading && !hasLoadedOnce;
  bool get isPageLoading => isLoading && hasLoadedOnce;
  bool get hasActiveFilters =>
      searchQuery.isNotEmpty || statusFilter != null;

  int get startItem =>
      (totalElements == 0 || drivers.isEmpty) ? 0 : (currentPage * pageSize) + 1;
  int get endItem => (totalElements == 0 || drivers.isEmpty)
      ? 0
      : (currentPage * pageSize) + drivers.length;
  int get displayPage => currentPage + 1;
  int get displayTotalPages => totalPages > 0 ? totalPages : 1;
  bool get canGoPrevious => !isLoading && currentPage > 0;
  bool get canGoNext => !isLoading && !isLast && (currentPage + 1 < totalPages);

  DriverListState copyWith({
    List<DriverEntity>? drivers,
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
    String? sortBy,
    String? sortDir,
  }) {
    return DriverListState(
      drivers: drivers ?? this.drivers,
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
      sortBy: sortBy ?? this.sortBy,
      sortDir: sortDir ?? this.sortDir,
    );
  }
}

class DriverFormState {
  final bool isSaving;
  final bool isSuccess;
  final String? errorMessage;
  final DriverEntity? driver;

  const DriverFormState({
    this.isSaving = false,
    this.isSuccess = false,
    this.errorMessage,
    this.driver,
  });

  DriverFormState copyWith({
    bool? isSaving,
    bool? isSuccess,
    String? errorMessage,
    DriverEntity? driver,
    bool clearError = false,
  }) {
    return DriverFormState(
      isSaving: isSaving ?? this.isSaving,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      driver: driver ?? this.driver,
    );
  }
}
