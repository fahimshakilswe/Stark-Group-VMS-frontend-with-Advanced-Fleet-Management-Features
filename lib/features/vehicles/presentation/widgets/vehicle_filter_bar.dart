import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/enums/vehicle_enums.dart';

class VehicleFilterBar extends StatefulWidget {
  final String searchQuery;
  final String? selectedStatus;
  final String? selectedVehicleType;
  final String? selectedFuelType;
  final String? selectedBrand;
  final String? selectedModel;
  final String? selectedColor;
  final int? minYear;
  final int? maxYear;
  final String sortBy;
  final String sortDir;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<String?> onStatusChanged;
  final ValueChanged<String?> onVehicleTypeChanged;
  final ValueChanged<String?> onFuelTypeChanged;
  final ValueChanged<String?> onBrandChanged;
  final ValueChanged<String?> onModelChanged;
  final ValueChanged<String?> onColorChanged;
  final void Function(int? minYear, int? maxYear) onYearRangeChanged;
  final void Function(String sortBy, String sortDir) onSortChanged;
  final VoidCallback onRefresh;
  final VoidCallback onClearFilters;

  const VehicleFilterBar({
    super.key,
    required this.searchQuery,
    required this.selectedStatus,
    this.selectedVehicleType,
    this.selectedFuelType,
    this.selectedBrand,
    this.selectedModel,
    this.selectedColor,
    this.minYear,
    this.maxYear,
    this.sortBy = 'createdAt',
    this.sortDir = 'desc',
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onStatusChanged,
    required this.onVehicleTypeChanged,
    required this.onFuelTypeChanged,
    required this.onBrandChanged,
    required this.onModelChanged,
    required this.onColorChanged,
    required this.onYearRangeChanged,
    required this.onSortChanged,
    required this.onRefresh,
    required this.onClearFilters,
  });

  @override
  State<VehicleFilterBar> createState() => _VehicleFilterBarState();
}

class _VehicleFilterBarState extends State<VehicleFilterBar> {
  late final TextEditingController _searchController;
  late final TextEditingController _brandController;
  late final TextEditingController _modelController;
  late final TextEditingController _colorController;
  late final TextEditingController _minYearController;
  late final TextEditingController _maxYearController;
  final FocusNode _searchFocusNode = FocusNode();
  bool _showAdvanced = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
    _searchController.addListener(_onControllerChange);
    _brandController = TextEditingController(text: widget.selectedBrand ?? '');
    _modelController = TextEditingController(text: widget.selectedModel ?? '');
    _colorController = TextEditingController(text: widget.selectedColor ?? '');
    _minYearController = TextEditingController(
      text: widget.minYear?.toString() ?? '',
    );
    _maxYearController = TextEditingController(
      text: widget.maxYear?.toString() ?? '',
    );
    _showAdvanced = _hasAdvancedFilters;
  }

  bool get _hasAdvancedFilters =>
      (widget.selectedBrand?.isNotEmpty ?? false) ||
      (widget.selectedModel?.isNotEmpty ?? false) ||
      (widget.selectedColor?.isNotEmpty ?? false) ||
      widget.minYear != null ||
      widget.maxYear != null;

  void _onControllerChange() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant VehicleFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != oldWidget.searchQuery &&
        widget.searchQuery.isEmpty &&
        _searchController.text.isNotEmpty) {
      _searchController.clear();
    }
    if (widget.selectedBrand != oldWidget.selectedBrand &&
        (widget.selectedBrand ?? '') != _brandController.text) {
      _brandController.text = widget.selectedBrand ?? '';
    }
    if (widget.selectedModel != oldWidget.selectedModel &&
        (widget.selectedModel ?? '') != _modelController.text) {
      _modelController.text = widget.selectedModel ?? '';
    }
    if (widget.selectedColor != oldWidget.selectedColor &&
        (widget.selectedColor ?? '') != _colorController.text) {
      _colorController.text = widget.selectedColor ?? '';
    }
    if (widget.minYear != oldWidget.minYear) {
      final text = widget.minYear?.toString() ?? '';
      if (_minYearController.text != text) _minYearController.text = text;
    }
    if (widget.maxYear != oldWidget.maxYear) {
      final text = widget.maxYear?.toString() ?? '';
      if (_maxYearController.text != text) _maxYearController.text = text;
    }
    if (_hasAdvancedFilters && !_showAdvanced) {
      _showAdvanced = true;
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_onControllerChange);
    _searchController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _colorController.dispose();
    _minYearController.dispose();
    _maxYearController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _clearAll() {
    _searchController.clear();
    _brandController.clear();
    _modelController.clear();
    _colorController.clear();
    _minYearController.clear();
    _maxYearController.clear();
    widget.onClearFilters();
  }

  void _applyYearRange() {
    final min = int.tryParse(_minYearController.text.trim());
    final max = int.tryParse(_maxYearController.text.trim());
    widget.onYearRangeChanged(min, max);
  }

  @override
  Widget build(BuildContext context) {
    final hasActiveFilter = widget.searchQuery.isNotEmpty ||
        _searchController.text.isNotEmpty ||
        (widget.selectedStatus != null && widget.selectedStatus != 'ALL') ||
        (widget.selectedVehicleType != null &&
            widget.selectedVehicleType != 'ALL') ||
        (widget.selectedFuelType != null &&
            widget.selectedFuelType != 'ALL') ||
        _hasAdvancedFilters;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 820;

              final searchBox = ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWide ? 380 : double.infinity,
                  minWidth: 240,
                ),
                child: SizedBox(
                  height: 40,
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: widget.onSearchChanged,
                    textInputAction: TextInputAction.search,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.charcoal,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          'Search by vehicle number, brand, model or driver...',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: AppColors.deepBlue,
                      ),
                      prefixIconConstraints: const BoxConstraints(minWidth: 38),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear_rounded,
                                size: 17,
                                color: AppColors.textSecondary,
                              ),
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                widget.onClearSearch();
                              },
                            )
                          : null,
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ),
              );

              final filterControls = Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _buildDropdown(
                    value: widget.selectedStatus ?? 'ALL',
                    items: [
                      const DropdownMenuItem(
                        value: 'ALL',
                        child: Text('All Statuses'),
                      ),
                      ...VehicleStatus.values.map(
                        (s) => DropdownMenuItem(
                          value: s.name,
                          child: Text(s.displayName),
                        ),
                      ),
                    ],
                    onChanged: (val) =>
                        widget.onStatusChanged(val == 'ALL' ? null : val),
                  ),
                  _buildDropdown(
                    value: widget.selectedVehicleType ?? 'ALL',
                    items: [
                      const DropdownMenuItem(
                        value: 'ALL',
                        child: Text('All Types'),
                      ),
                      ...VehicleType.values.map(
                        (t) => DropdownMenuItem(
                          value: t.name,
                          child: Text(t.displayName),
                        ),
                      ),
                    ],
                    onChanged: (val) =>
                        widget.onVehicleTypeChanged(val == 'ALL' ? null : val),
                  ),
                  _buildDropdown(
                    value: widget.selectedFuelType ?? 'ALL',
                    items: [
                      const DropdownMenuItem(
                        value: 'ALL',
                        child: Text('All Fuels'),
                      ),
                      ...FuelType.values.map(
                        (f) => DropdownMenuItem(
                          value: f.name,
                          child: Text(f.displayName),
                        ),
                      ),
                    ],
                    onChanged: (val) =>
                        widget.onFuelTypeChanged(val == 'ALL' ? null : val),
                  ),
                  // Sort selector
                  _buildDropdown(
                    value: '${widget.sortBy}:${widget.sortDir}',
                    items: const [
                      DropdownMenuItem(
                        value: 'createdAt:desc',
                        child: Text('Sort: Newest'),
                      ),
                      DropdownMenuItem(
                        value: 'vehicleNumber:asc',
                        child: Text('Sort: Vehicle # A-Z'),
                      ),
                      DropdownMenuItem(
                        value: 'brand:asc',
                        child: Text('Sort: Brand A-Z'),
                      ),
                      DropdownMenuItem(
                        value: 'model:asc',
                        child: Text('Sort: Model A-Z'),
                      ),
                      DropdownMenuItem(
                        value: 'manufacturingYear:desc',
                        child: Text('Sort: Year Newest'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val == null) return;
                      final parts = val.split(':');
                      widget.onSortChanged(parts[0], parts[1]);
                    },
                  ),
                  // Toggle advanced filters
                  _buildIconTextButton(
                    icon: _showAdvanced
                        ? Icons.expand_less_rounded
                        : Icons.tune_rounded,
                    label: 'More Filters',
                    active: _showAdvanced || _hasAdvancedFilters,
                    onPressed: () =>
                        setState(() => _showAdvanced = !_showAdvanced),
                  ),
                  // Refresh
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.refresh_rounded, size: 19),
                      tooltip: 'Refresh list',
                      color: AppColors.deepBlue,
                      onPressed: widget.onRefresh,
                    ),
                  ),
                  if (hasActiveFilter)
                    TextButton.icon(
                      onPressed: _clearAll,
                      icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                      label: const Text('Clear'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.red,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                    ),
                ],
              );

              if (isWide) {
                return Row(
                  children: [
                    Expanded(child: searchBox),
                    const SizedBox(width: 12),
                    filterControls,
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  searchBox,
                  const SizedBox(height: 12),
                  filterControls,
                ],
              );
            },
          ),
          if (_showAdvanced) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _buildTextFilter(
                      controller: _brandController,
                      label: 'Brand',
                      hint: 'e.g. Toyota',
                      onChanged: widget.onBrandChanged,
                    ),
                    _buildTextFilter(
                      controller: _modelController,
                      label: 'Model',
                      hint: 'e.g. Corolla Altis',
                      onChanged: widget.onModelChanged,
                    ),
                    _buildTextFilter(
                      controller: _colorController,
                      label: 'Color',
                      hint: 'e.g. Silver',
                      onChanged: widget.onColorChanged,
                    ),
                    _buildYearFilter(
                      controller: _minYearController,
                      label: 'Min Year',
                      hint: 'e.g. 2018',
                    ),
                    _buildYearFilter(
                      controller: _maxYearController,
                      label: 'Max Year',
                      hint: 'e.g. 2024',
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTextFilter({
    required TextEditingController controller,
    required String label,
    required String hint,
    required ValueChanged<String?> onChanged,
  }) {
    return SizedBox(
      width: 190,
      child: TextField(
        controller: controller,
        onChanged: (value) => onChanged(value),
        style: const TextStyle(fontSize: 13, color: AppColors.charcoal),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: const TextStyle(fontSize: 12.5),
          hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        ),
      ),
    );
  }

  Widget _buildYearFilter({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    return SizedBox(
      width: 130,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
        ],
        onChanged: (_) => _applyYearRange(),
        style: const TextStyle(fontSize: 13, color: AppColors.charcoal),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: const TextStyle(fontSize: 12.5),
          hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        ),
      ),
    );
  }

  Widget _buildIconTextButton({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 40,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 17),
        label: Text(label, style: const TextStyle(fontSize: 12.5)),
        style: OutlinedButton.styleFrom(
          foregroundColor: active ? AppColors.corporateBlue : AppColors.charcoal,
          backgroundColor: active ? AppColors.infoBackground : AppColors.white,
          side: BorderSide(
            color: active ? AppColors.infoBorder : AppColors.border,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          minimumSize: const Size(0, 34),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.any((i) => i.value == value) ? value : items.first.value,
          items: items,
          onChanged: onChanged,
          icon: const Icon(
            Icons.arrow_drop_down,
            color: AppColors.textSecondary,
            size: 20,
          ),
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.charcoal,
            fontWeight: FontWeight.w500,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
