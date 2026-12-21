import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/utils/formatters.dart';
import 'package:stark_vms_frontend/core/utils/validators.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/core/widgets/app_card.dart';
import 'package:stark_vms_frontend/features/maintenance/domain/enums/maintenance_type.dart';

class MaintenanceFormData {
  final String serviceDate;
  final String maintenanceType;
  final double cost;
  final String? workshop;
  final String? description;

  const MaintenanceFormData({
    required this.serviceDate,
    required this.maintenanceType,
    required this.cost,
    this.workshop,
    this.description,
  });
}

/// Reusable maintenance record form with validation, date picker and numeric cost.
class MaintenanceForm extends StatefulWidget {
  final String? vehicleNumber;
  final String? initialServiceDate;
  final String? initialMaintenanceType;
  final double? initialCost;
  final String? initialWorkshop;
  final String? initialDescription;
  final bool isSaving;
  final String? errorMessage;
  final void Function(MaintenanceFormData data) onSubmit;
  final VoidCallback onCancel;
  final bool isEdit;

  const MaintenanceForm({
    super.key,
    this.vehicleNumber,
    this.initialServiceDate,
    this.initialMaintenanceType,
    this.initialCost,
    this.initialWorkshop,
    this.initialDescription,
    this.isSaving = false,
    this.errorMessage,
    required this.onSubmit,
    required this.onCancel,
    this.isEdit = false,
  });

  @override
  State<MaintenanceForm> createState() => _MaintenanceFormState();
}

class _MaintenanceFormState extends State<MaintenanceForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _costController;
  late final TextEditingController _workshopController;
  late final TextEditingController _notesController;
  MaintenanceType _type = MaintenanceType.OIL_CHANGE;
  DateTime? _serviceDate;
  bool _showDateError = false;

  @override
  void initState() {
    super.initState();
    _costController = TextEditingController(
      text: widget.initialCost != null
          ? widget.initialCost!.toStringAsFixed(2)
          : '',
    );
    _workshopController =
        TextEditingController(text: widget.initialWorkshop ?? '');
    _notesController =
        TextEditingController(text: widget.initialDescription ?? '');
    if (widget.initialMaintenanceType != null) {
      _type = MaintenanceType.fromString(widget.initialMaintenanceType) ??
          MaintenanceType.OIL_CHANGE;
    }
    if (widget.initialServiceDate != null) {
      _serviceDate = Formatters.tryParseDate(widget.initialServiceDate);
    }
  }

  @override
  void dispose() {
    _costController.dispose();
    _workshopController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _serviceDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1990),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _serviceDate = picked);
    }
  }

  void _submit() {
    if (widget.isSaving) return;
    final formValid = _formKey.currentState!.validate();
    if (!formValid || _serviceDate == null) {
      setState(() => _showDateError = _serviceDate == null);
      return;
    }
    setState(() => _showDateError = false);
    final cost = double.parse(_costController.text.trim());
    final workshop = _workshopController.text.trim();
    final notes = _notesController.text.trim();
    widget.onSubmit(
      MaintenanceFormData(
        serviceDate: Formatters.formatApiDate(_serviceDate!),
        maintenanceType: _type.name,
        cost: cost,
        workshop: workshop.isEmpty ? null : workshop,
        description: notes.isEmpty ? null : notes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 768;

    return AppCard(
      title: widget.isEdit ? 'Edit Maintenance Record' : 'Add Maintenance Record',
      subtitle: widget.vehicleNumber != null
          ? 'Vehicle: ${widget.vehicleNumber}'
          : 'Record service details for this vehicle.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.destructiveBackground,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.destructiveBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: AppColors.red, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.errorMessage!,
                        style: const TextStyle(
                          color: AppColors.red,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (widget.vehicleNumber != null) ...[
              _label('Vehicle'),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.softGray,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  widget.vehicleNumber!,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.deepBlue,
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],
            _responsiveRow(
              isDesktop: isDesktop,
              first: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Service Date', required: true),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: widget.isSaving ? null : _pickDate,
                    borderRadius: BorderRadius.circular(8),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.calendar_today_outlined,
                            size: 18, color: AppColors.textSecondary),
                        errorText: _serviceDate == null && _showDateError
                            ? 'Service date is required'
                            : null,
                      ),
                      child: Text(
                        _serviceDate != null
                            ? Formatters.formatDisplayDateValue(_serviceDate)
                            : 'Select service date',
                        style: TextStyle(
                          fontSize: 14,
                          color: _serviceDate != null
                              ? AppColors.charcoal
                              : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              second: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Maintenance Type', required: true),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.build_outlined,
                            size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<MaintenanceType>(
                              value: _type,
                              items: MaintenanceType.values
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(t.displayName),
                                    ),
                                  )
                                  .toList(),
                              onChanged: widget.isSaving
                                  ? null
                                  : (value) {
                                      if (value != null) {
                                        setState(() => _type = value);
                                      }
                                    },
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.charcoal,
                              ),
                              isExpanded: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _responsiveRow(
              isDesktop: isDesktop,
              first: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Cost (BDT)', required: true),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _costController,
                    validator: Validators.validateMaintenanceCost,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.charcoal),
                    decoration: const InputDecoration(
                      hintText: 'e.g. 125.50',
                      prefixIcon: Icon(Icons.payments_outlined,
                          size: 18, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
              second: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Workshop / Vendor'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _workshopController,
                    validator: Validators.validateWorkshop,
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.charcoal),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Stark Auto Care',
                      prefixIcon: Icon(Icons.store_outlined,
                          size: 18, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _label('Notes'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _notesController,
              validator: Validators.validateMaintenanceNotes,
              maxLines: 3,
              style: const TextStyle(fontSize: 14, color: AppColors.charcoal),
              decoration: const InputDecoration(
                hintText: 'Describe the service performed...',
              ),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton(
                  label: 'Cancel',
                  variant: AppButtonVariant.outline,
                  onPressed: widget.isSaving ? null : widget.onCancel,
                ),
                const SizedBox(width: 12),
                AppButton(
                  label:
                      widget.isEdit ? 'Save Changes' : 'Add Maintenance Record',
                  icon: widget.isEdit
                      ? Icons.check_rounded
                      : Icons.add_rounded,
                  isLoading: widget.isSaving,
                  onPressed: widget.isSaving ? null : _submit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text, {bool required = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColors.deepBlue,
        ),
        children: [
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(
                color: AppColors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }

  Widget _responsiveRow({
    required bool isDesktop,
    required Widget first,
    required Widget second,
  }) {
    if (!isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [first, const SizedBox(height: 18), second],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 24),
        Expanded(child: second),
      ],
    );
  }
}
