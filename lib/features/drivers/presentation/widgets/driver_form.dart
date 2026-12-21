import 'package:flutter/material.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/utils/formatters.dart';
import 'package:stark_vms_frontend/core/utils/validators.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/core/widgets/app_card.dart';
import 'package:stark_vms_frontend/features/drivers/domain/entities/driver_entity.dart';
import 'package:stark_vms_frontend/features/drivers/domain/enums/driver_status.dart';

class DriverFormData {
  final String fullName;
  final String phoneNumber;
  final String email;
  final String licenceNumber;
  final String licenceExpiryDate;
  final String? address;
  final String status;

  const DriverFormData({
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.licenceNumber,
    required this.licenceExpiryDate,
    this.address,
    required this.status,
  });
}

class DriverForm extends StatefulWidget {
  final DriverEntity? initialDriver;
  final bool isSaving;
  final String? errorMessage;
  final void Function(DriverFormData data) onSubmit;
  final VoidCallback onCancel;

  const DriverForm({
    super.key,
    this.initialDriver,
    this.isSaving = false,
    this.errorMessage,
    required this.onSubmit,
    required this.onCancel,
  });

  @override
  State<DriverForm> createState() => _DriverFormState();
}

class _DriverFormState extends State<DriverForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _licenceController;
  late final TextEditingController _addressController;
  DriverStatus _status = DriverStatus.ACTIVE;
  DateTime? _licenceExpiry;
  bool _showExpiryError = false;

  @override
  void initState() {
    super.initState();
    final d = widget.initialDriver;
    _fullNameController = TextEditingController(text: d?.fullName ?? '');
    _phoneController = TextEditingController(text: d?.phoneNumber ?? '');
    _emailController = TextEditingController(text: d?.email ?? '');
    _licenceController = TextEditingController(text: d?.licenceNumber ?? '');
    _addressController = TextEditingController(text: d?.address ?? '');
    if (d != null) {
      _status = DriverStatus.fromString(d.status) ?? DriverStatus.ACTIVE;
      _licenceExpiry = Formatters.tryParseDate(d.licenceExpiryDate);
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _licenceController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final initial = _licenceExpiry ?? now.add(const Duration(days: 365));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1990),
      lastDate: DateTime(now.year + 30),
    );
    if (picked != null) {
      setState(() {
        _licenceExpiry = picked;
        _showExpiryError = false;
      });
    }
  }

  void _submit() {
    if (widget.isSaving) return;
    final valid = _formKey.currentState!.validate();
    if (!valid || _licenceExpiry == null) {
      setState(() => _showExpiryError = _licenceExpiry == null);
      return;
    }
    final address = _addressController.text.trim();
    widget.onSubmit(
      DriverFormData(
        fullName: _fullNameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        email: _emailController.text.trim().toLowerCase(),
        licenceNumber: _licenceController.text.trim(),
        licenceExpiryDate: Formatters.formatApiDate(_licenceExpiry!),
        address: address.isEmpty ? null : address,
        status: _status.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 768;
    return AppCard(
      title: widget.initialDriver == null ? 'Driver Information' : 'Edit Driver Details',
      subtitle:
          'Email, phone number and licence number must be unique across drivers.',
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
            _responsiveRow(
              isDesktop: isDesktop,
              first: TextFormField(
                controller: _fullNameController,
                validator: Validators.validateFullName,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  hintText: 'e.g. Rahim Uddin',
                  prefixIcon: Icon(Icons.person_outline_rounded, size: 18),
                ),
              ),
              second: TextFormField(
                controller: _phoneController,
                validator: Validators.validateRequiredPhone,
                keyboardType: TextInputType.phone,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  labelText: 'Phone Number *',
                  hintText: 'e.g. +8801711000001',
                  prefixIcon: Icon(Icons.phone_outlined, size: 18),
                ),
              ),
            ),
            const SizedBox(height: 18),
            _responsiveRow(
              isDesktop: isDesktop,
              first: TextFormField(
                controller: _emailController,
                validator: Validators.validateEmail,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  hintText: 'e.g. rahim.uddin@stark.com',
                  prefixIcon: Icon(Icons.email_outlined, size: 18),
                ),
              ),
              second: TextFormField(
                controller: _licenceController,
                validator: Validators.validateLicenceNumber,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  labelText: 'Driving Licence Number *',
                  hintText: 'e.g. DL-DHA-2026-0001',
                  prefixIcon: Icon(Icons.badge_outlined, size: 18),
                ),
              ),
            ),
            const SizedBox(height: 18),
            _responsiveRow(
              isDesktop: isDesktop,
              first: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Licence Expiry Date *',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepBlue,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: widget.isSaving ? null : _pickExpiry,
                    borderRadius: BorderRadius.circular(8),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.calendar_today_outlined,
                            size: 18, color: AppColors.textSecondary),
                        errorText: _showExpiryError
                            ? 'Licence expiry date is required'
                            : null,
                      ),
                      child: Text(
                        _licenceExpiry != null
                            ? Formatters.formatDisplayDateValue(_licenceExpiry)
                            : 'Select licence expiry date',
                        style: TextStyle(
                          fontSize: 14,
                          color: _licenceExpiry != null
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
                  const Text(
                    'Driver Status *',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepBlue,
                    ),
                  ),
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
                        const Icon(Icons.shield_outlined,
                            size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<DriverStatus>(
                              value: _status,
                              items: DriverStatus.values
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s.displayName),
                                    ),
                                  )
                                  .toList(),
                              onChanged: widget.isSaving
                                  ? null
                                  : (value) {
                                      if (value != null) {
                                        setState(() => _status = value);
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
            TextFormField(
              controller: _addressController,
              validator: Validators.validateAddress,
              maxLines: 2,
              style: const TextStyle(fontSize: 14),
              decoration: const InputDecoration(
                labelText: 'Address',
                hintText: 'e.g. Dhanmondi, Dhaka',
                prefixIcon: Icon(Icons.location_on_outlined, size: 18),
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
                  label: widget.initialDriver == null
                      ? 'Create Driver'
                      : 'Save Changes',
                  icon: widget.initialDriver == null
                      ? Icons.add_rounded
                      : Icons.check_rounded,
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
