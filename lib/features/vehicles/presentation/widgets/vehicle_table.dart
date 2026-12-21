import 'package:flutter/material.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/widgets/app_badge.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/entities/vehicle_entity.dart';

class VehicleTable extends StatelessWidget {
  final List<VehicleEntity> vehicles;
  final String? sortBy;
  final String? sortDir;
  final ValueChanged<String>? onSort;
  final void Function(VehicleEntity vehicle) onView;
  final void Function(VehicleEntity vehicle) onEdit;
  final void Function(VehicleEntity vehicle) onDelete;

  const VehicleTable({
    super.key,
    required this.vehicles,
    this.sortBy,
    this.sortDir,
    this.onSort,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth:
                    constraints.maxWidth > 1250 ? constraints.maxWidth : 1250,
              ),
              child: DataTable(
                headingRowHeight: 48,
                dataRowMinHeight: 56,
                dataRowMaxHeight: 62,
                columnSpacing: 18,
                horizontalMargin: 20,
                headingRowColor: WidgetStateProperty.all(AppColors.softGray),
                dataRowColor: WidgetStateProperty.resolveWith<Color?>((states) {
                  if (states.contains(WidgetState.hovered)) {
                    return AppColors.infoBackground.withValues(alpha: 0.38);
                  }
                  return AppColors.white;
                }),
                dividerThickness: 1,
                border: const TableBorder(
                  horizontalInside:
                      BorderSide(color: AppColors.borderSubtle, width: 1),
                ),
                columns: [
                  DataColumn(
                    label: _HeaderCell(
                      'VEHICLE NUMBER',
                      sortField: 'vehicleNumber',
                      activeSortBy: sortBy,
                      sortDir: sortDir,
                      onSort: onSort,
                    ),
                  ),
                  DataColumn(
                    label: _HeaderCell(
                      'TYPE',
                      sortField: 'vehicleType',
                      activeSortBy: sortBy,
                      sortDir: sortDir,
                      onSort: onSort,
                    ),
                  ),
                  DataColumn(
                    label: _HeaderCell(
                      'BRAND',
                      sortField: 'brand',
                      activeSortBy: sortBy,
                      sortDir: sortDir,
                      onSort: onSort,
                    ),
                  ),
                  DataColumn(
                    label: _HeaderCell(
                      'MODEL',
                      sortField: 'model',
                      activeSortBy: sortBy,
                      sortDir: sortDir,
                      onSort: onSort,
                    ),
                  ),
                  DataColumn(
                    label: _HeaderCell(
                      'YEAR',
                      sortField: 'manufacturingYear',
                      activeSortBy: sortBy,
                      sortDir: sortDir,
                      onSort: onSort,
                    ),
                  ),
                  const DataColumn(label: _HeaderCell('COLOR')),
                  DataColumn(
                    label: _HeaderCell(
                      'FUEL TYPE',
                      sortField: 'fuelType',
                      activeSortBy: sortBy,
                      sortDir: sortDir,
                      onSort: onSort,
                    ),
                  ),
                  const DataColumn(label: _HeaderCell('SEATS')),
                  DataColumn(
                    label: _HeaderCell(
                      'DRIVER NAME',
                      sortField: 'driverName',
                      activeSortBy: sortBy,
                      sortDir: sortDir,
                      onSort: onSort,
                    ),
                  ),
                  const DataColumn(label: _HeaderCell('DRIVER PHONE')),
                  DataColumn(
                    label: _HeaderCell(
                      'STATUS',
                      sortField: 'status',
                      activeSortBy: sortBy,
                      sortDir: sortDir,
                      onSort: onSort,
                    ),
                  ),
                  const DataColumn(
                    label: _HeaderCell('ACTIONS', alignRight: true),
                  ),
                ],
                rows: vehicles.map((v) {
                  return DataRow(
                    cells: [
                      // Vehicle Number
                      DataCell(
                        InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () => onView(v),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.infoBackground,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.infoBorder),
                            ),
                            child: Text(
                              v.vehicleNumber,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                                color: AppColors.deepBlue,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Vehicle Type
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _typeIcon(v.vehicleType),
                              size: 15,
                              color: AppColors.corporateBlue,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              v.vehicleType,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.charcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Brand
                      DataCell(
                        Text(
                          v.brand,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.charcoal,
                          ),
                        ),
                      ),
                      // Model
                      DataCell(
                        Text(
                          v.model,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      // Manufacturing Year
                      DataCell(
                        Text(
                          v.manufacturingYear != null
                              ? v.manufacturingYear.toString()
                              : '—',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      // Color
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (v.color != null &&
                                v.color!.trim().isNotEmpty) ...[
                              Container(
                                width: 11,
                                height: 11,
                                decoration: BoxDecoration(
                                  color: _parseColor(v.color!),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.border),
                                ),
                              ),
                              const SizedBox(width: 7),
                            ],
                            Text(
                              v.color != null && v.color!.trim().isNotEmpty
                                  ? v.color!
                                  : '—',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Fuel Type
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.softGray,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_gas_station_outlined,
                                size: 12.5,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                v.fuelType,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Seating Capacity
                      DataCell(
                        Text(
                          v.seatingCapacity != null
                              ? '${v.seatingCapacity} seats'
                              : '—',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      // Driver Name
                      DataCell(
                        Text(
                          v.driverName != null &&
                                  v.driverName!.trim().isNotEmpty
                              ? v.driverName!
                              : 'Unassigned',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: v.driverName != null &&
                                    v.driverName!.trim().isNotEmpty
                                ? FontWeight.w500
                                : FontWeight.normal,
                            color: v.driverName != null &&
                                    v.driverName!.trim().isNotEmpty
                                ? AppColors.charcoal
                                : AppColors.textMuted,
                            fontStyle: v.driverName != null &&
                                    v.driverName!.trim().isNotEmpty
                                ? FontStyle.normal
                                : FontStyle.italic,
                          ),
                        ),
                      ),
                      // Driver Phone
                      DataCell(
                        Text(
                          v.driverPhone != null &&
                                  v.driverPhone!.trim().isNotEmpty
                              ? v.driverPhone!
                              : '—',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      // Status
                      DataCell(
                        AppBadge.fromStatus(v.status),
                      ),
                      // Actions
                      DataCell(
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _TableActionButton(
                              icon: Icons.visibility_outlined,
                              tooltip: 'View vehicle details',
                              color: AppColors.deepBlue,
                              bgColor: AppColors.softGray,
                              borderColor: AppColors.border,
                              onPressed: () => onView(v),
                            ),
                            const SizedBox(width: 8),
                            _TableActionButton(
                              icon: Icons.edit_outlined,
                              tooltip: 'Edit vehicle',
                              color: AppColors.corporateBlue,
                              bgColor: AppColors.infoBackground,
                              borderColor: AppColors.infoBorder,
                              onPressed: () => onEdit(v),
                            ),
                            const SizedBox(width: 8),
                            _TableActionButton(
                              icon: Icons.delete_outline_rounded,
                              tooltip: 'Delete vehicle',
                              color: AppColors.red,
                              bgColor: AppColors.destructiveBackground,
                              borderColor: AppColors.destructiveBorder,
                              onPressed: () => onDelete(v),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _typeIcon(String vehicleType) {
    switch (vehicleType.trim().toUpperCase()) {
      case 'TRUCK':
        return Icons.local_shipping_outlined;
      case 'VAN':
      case 'MICROBUS':
      case 'BUS':
        return Icons.airport_shuttle_outlined;
      case 'PICKUP':
        return Icons.fire_truck_outlined;
      case 'MOTORCYCLE':
        return Icons.two_wheeler_outlined;
      case 'SUV':
      case 'CAR':
      default:
        return Icons.directions_car_outlined;
    }
  }

  Color _parseColor(String colorName) {
    final lower = colorName.toLowerCase().trim();
    if (lower.contains('red')) return Colors.red;
    if (lower.contains('blue')) return Colors.blue;
    if (lower.contains('green')) return Colors.green;
    if (lower.contains('black')) return Colors.black;
    if (lower.contains('white')) return Colors.white;
    if (lower.contains('silver') ||
        lower.contains('grey') ||
        lower.contains('gray')) {
      return Colors.grey;
    }
    if (lower.contains('yellow')) return Colors.amber;
    if (lower.contains('orange')) return Colors.orange;
    return AppColors.corporateBlue;
  }
}

class _TableActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final Color bgColor;
  final Color borderColor;
  final VoidCallback onPressed;

  const _TableActionButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.bgColor,
    required this.borderColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          borderRadius: BorderRadius.circular(7),
          onTap: onPressed,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: borderColor),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String label;
  final bool alignRight;
  final String? sortField;
  final String? activeSortBy;
  final String? sortDir;
  final ValueChanged<String>? onSort;

  const _HeaderCell(
    this.label, {
    this.alignRight = false,
    this.sortField,
    this.activeSortBy,
    this.sortDir,
    this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final canSort = sortField != null && onSort != null;
    final isActive = canSort && activeSortBy == sortField;

    final textWidget = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: isActive ? AppColors.corporateBlue : AppColors.deepBlue,
            letterSpacing: 0.5,
          ),
        ),
        if (canSort) ...[
          const SizedBox(width: 4),
          Icon(
            isActive
                ? (sortDir == 'asc'
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded)
                : Icons.unfold_more_rounded,
            size: 14,
            color: isActive ? AppColors.corporateBlue : AppColors.textMuted,
          ),
        ],
      ],
    );

    return Container(
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
      child: canSort
          ? InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: () => onSort!(sortField!),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: textWidget,
              ),
            )
          : textWidget,
    );
  }
}
