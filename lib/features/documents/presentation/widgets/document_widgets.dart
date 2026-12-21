import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/utils/file_download_helper.dart';
import 'package:stark_vms_frontend/core/utils/file_picker_helper.dart';
import 'package:stark_vms_frontend/core/utils/formatters.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/app_badge.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/core/widgets/confirm_dialog.dart';
import 'package:stark_vms_frontend/features/documents/domain/entities/vehicle_document_entity.dart';
import 'package:stark_vms_frontend/features/documents/domain/enums/document_enums.dart';
import 'package:stark_vms_frontend/features/documents/domain/utils/document_file_utils.dart';
import 'package:stark_vms_frontend/features/documents/presentation/providers/document_providers.dart';

export 'package:stark_vms_frontend/features/documents/domain/utils/document_file_utils.dart';

/// Shows the upload dialog for a vehicle document.
Future<bool?> showDocumentUploadDialog(
  BuildContext context, {
  required int vehicleId,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => DocumentUploadDialog(vehicleId: vehicleId),
  );
}

class DocumentUploadDialog extends ConsumerStatefulWidget {
  final int vehicleId;

  const DocumentUploadDialog({super.key, required this.vehicleId});

  @override
  ConsumerState<DocumentUploadDialog> createState() =>
      _DocumentUploadDialogState();
}

class _DocumentUploadDialogState extends ConsumerState<DocumentUploadDialog> {
  final _formKey = GlobalKey<FormState>();
  DocumentType _documentType = DocumentType.REGISTRATION;
  DateTime? _issueDate;
  DateTime? _expiryDate;
  PickedFileData? _pickedFile;
  String? _fileError;
  String? _submitError;
  bool _submitting = false;

  Future<void> _pickFile() async {
    if (_submitting) return;
    final file = await pickFileFromDevice(accept: '.pdf,.jpg,.jpeg,.png');
    if (!mounted) return;
    if (file == null) return;
    final error = validatePickedFile(file);
    setState(() {
      _pickedFile = error == null ? file : null;
      _fileError = error;
    });
  }

  Future<void> _pickDate({required bool isIssue}) async {
    final now = DateTime.now();
    final initial = isIssue ? (_issueDate ?? now) : (_expiryDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1990),
      lastDate: DateTime(now.year + 20),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isIssue) {
        _issueDate = picked;
      } else {
        _expiryDate = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final fileError = validatePickedFile(_pickedFile);
    if (!_formKey.currentState!.validate() || fileError != null) {
      setState(() => _fileError = fileError);
      return;
    }
    if (_issueDate != null &&
        _expiryDate != null &&
        _expiryDate!.isBefore(_issueDate!)) {
      setState(() => _submitError = 'Expiry date cannot be before issue date.');
      return;
    }

    setState(() {
      _submitting = true;
      _submitError = null;
    });

    final file = _pickedFile!;
    final error = await ref
        .read(vehicleDocumentsProvider(widget.vehicleId).notifier)
        .uploadDocument(
          documentType: _documentType.name,
          issueDate: _issueDate != null
              ? Formatters.formatApiDate(_issueDate!)
              : null,
          expiryDate: _expiryDate != null
              ? Formatters.formatApiDate(_expiryDate!)
              : null,
          filename: file.name,
          bytes: file.bytes,
          contentType: detectDocumentMimeType(file),
        );

    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _submitting = false;
        _submitError = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uploadState = ref.watch(
      vehicleDocumentsProvider(widget.vehicleId).select(
        (s) => (isUploading: s.isUploading, progress: s.uploadProgress),
      ),
    );
    final isUploading = _submitting || uploadState.isUploading;

    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.upload_file_rounded,
                      color: AppColors.deepBlue,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Upload Vehicle Document',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepBlue,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: isUploading
                          ? null
                          : () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_submitError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.destructiveBackground,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.destructiveBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.red,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _submitError!,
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
                  const SizedBox(height: 16),
                ],
                const Text(
                  'Document Type *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepBlue,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<DocumentType>(
                  initialValue: _documentType,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.description_outlined, size: 18),
                  ),
                  items: DocumentType.values
                      .map(
                        (t) => DropdownMenuItem(
                          value: t,
                          child: Text(t.displayName),
                        ),
                      )
                      .toList(),
                  onChanged: isUploading
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _documentType = value);
                          }
                        },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Document File *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepBlue,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: isUploading ? null : _pickFile,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.softGray,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _fileError != null
                            ? AppColors.red
                            : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _pickedFile != null
                              ? Icons.insert_drive_file_rounded
                              : Icons.cloud_upload_outlined,
                          color: AppColors.corporateBlue,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _pickedFile == null
                              ? const Text(
                                  'Click to select PDF, JPG or PNG (max 10 MB)',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _pickedFile!.name,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.charcoal,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      Formatters.formatFileSize(
                                        _pickedFile!.size,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                        if (_pickedFile != null && !isUploading)
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            tooltip: 'Remove file',
                            onPressed: () {
                              setState(() {
                                _pickedFile = null;
                                _fileError = null;
                              });
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                if (_fileError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _fileError!,
                    style: const TextStyle(
                      color: AppColors.red,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildDateField(
                        label: 'Issue Date',
                        value: _issueDate,
                        onPick: () => _pickDate(isIssue: true),
                        onClear: isUploading
                            ? null
                            : () => setState(() => _issueDate = null),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildDateField(
                        label: 'Expiry Date',
                        value: _expiryDate,
                        onPick: () => _pickDate(isIssue: false),
                        onClear: isUploading
                            ? null
                            : () => setState(() => _expiryDate = null),
                      ),
                    ),
                  ],
                ),
                if (isUploading) ...[
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      minHeight: 7,
                      value: uploadState.progress > 0
                          ? uploadState.progress
                          : null,
                      backgroundColor: AppColors.surfaceSecondary,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.corporateBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    uploadState.progress > 0
                        ? 'Uploading... ${(uploadState.progress * 100).clamp(0, 100).toStringAsFixed(0)}%'
                        : 'Uploading...',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AppButton(
                      label: 'Cancel',
                      variant: AppButtonVariant.outline,
                      onPressed: isUploading
                          ? null
                          : () => Navigator.of(context).pop(false),
                    ),
                    const SizedBox(width: 12),
                    AppButton(
                      label: 'Upload Document',
                      icon: Icons.upload_rounded,
                      isLoading: isUploading,
                      onPressed: isUploading ? null : _submit,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? value,
    required VoidCallback onPick,
    required VoidCallback? onClear,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.deepBlue,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onPick,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value != null
                        ? Formatters.formatDisplayDateValue(value)
                        : 'Optional',
                    style: TextStyle(
                      fontSize: 13,
                      color: value != null
                          ? AppColors.charcoal
                          : AppColors.textMuted,
                    ),
                  ),
                ),
                if (value != null && onClear != null)
                  GestureDetector(
                    onTap: onClear,
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Shared widget displaying a document row/card with status badge and actions.
class DocumentListTileCard extends StatelessWidget {
  final VehicleDocumentEntity document;
  final VoidCallback? onDownload;
  final VoidCallback? onViewDetails;
  final VoidCallback? onDelete;
  final bool showVehicleNumber;
  final bool isBusy;

  const DocumentListTileCard({
    super.key,
    required this.document,
    this.onDownload,
    this.onViewDetails,
    this.onDelete,
    this.showVehicleNumber = false,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    final typeLabel =
        DocumentType.fromString(document.documentType)?.displayName ??
        document.documentType;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.infoBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.infoBorder),
                ),
                child: Icon(
                  _iconForType(document.documentType),
                  size: 19,
                  color: AppColors.deepBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      typeLabel,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      document.originalFilename,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (showVehicleNumber &&
                        document.vehicleNumber != null &&
                        document.vehicleNumber!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Vehicle: ${document.vehicleNumber}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepBlue,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AppBadge.fromExpiryStatus(document.expiryStatus),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              _meta(
                Icons.event_outlined,
                'Expiry: ${Formatters.formatDisplayDate(document.expiryDate)}',
              ),
              _meta(
                Icons.hourglass_bottom_rounded,
                Formatters.formatDaysUntilExpiry(document.daysUntilExpiry),
              ),
              if (document.fileSize != null)
                _meta(
                  Icons.storage_outlined,
                  Formatters.formatFileSize(document.fileSize),
                ),
            ],
          ),
          if (onDownload != null ||
              onViewDetails != null ||
              onDelete != null) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onViewDetails != null)
                  TextButton.icon(
                    onPressed: isBusy ? null : onViewDetails,
                    icon: const Icon(Icons.info_outline_rounded, size: 15),
                    label: const Text('Details'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.deepBlue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                  ),
                if (onDownload != null)
                  TextButton.icon(
                    onPressed: isBusy ? null : onDownload,
                    icon: const Icon(Icons.download_rounded, size: 15),
                    label: const Text('Download'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.corporateBlue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                  ),
                if (onDelete != null)
                  TextButton.icon(
                    onPressed: isBusy ? null : onDelete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 15),
                    label: const Text('Delete'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.red,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _meta(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13.5, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  IconData _iconForType(String type) {
    switch (type.trim().toUpperCase()) {
      case 'REGISTRATION':
        return Icons.badge_outlined;
      case 'TAX_TOKEN':
        return Icons.receipt_long_outlined;
      case 'INSURANCE':
        return Icons.shield_outlined;
      case 'FITNESS_CERTIFICATE':
        return Icons.verified_outlined;
      default:
        return Icons.description_outlined;
    }
  }
}

/// Shows details for a single document with download and delete actions.
Future<void> showDocumentDetailsDialog(
  BuildContext context, {
  required int vehicleId,
  required VehicleDocumentEntity document,
  required VehicleDocumentsNotifier notifier,
}) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Document Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepBlue,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _detailRow(
                  'Document Type',
                  DocumentType.fromString(document.documentType)?.displayName ??
                      document.documentType,
                ),
                _detailRow('Filename', document.originalFilename),
                if (document.vehicleNumber != null)
                  _detailRow('Vehicle', document.vehicleNumber!),
                _detailRow(
                  'Expiry Status',
                  null,
                  trailing: AppBadge.fromExpiryStatus(document.expiryStatus),
                ),
                _detailRow(
                  'Issue Date',
                  Formatters.formatDisplayDate(document.issueDate),
                ),
                _detailRow(
                  'Expiry Date',
                  Formatters.formatDisplayDate(document.expiryDate),
                ),
                _detailRow(
                  'Time to Expiry',
                  Formatters.formatDaysUntilExpiry(document.daysUntilExpiry),
                ),
                _detailRow(
                  'File Size',
                  Formatters.formatFileSize(document.fileSize),
                ),
                _detailRow(
                  'Content Type',
                  document.contentType.isEmpty ? '—' : document.contentType,
                ),
                _detailRow('Status', document.status),
                _detailRow('Uploaded By', document.uploadedBy ?? '—'),
                _detailRow(
                  'Uploaded At',
                  Formatters.formatDisplayDateTime(document.uploadedAt),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AppButton(
                      label: 'Close',
                      variant: AppButtonVariant.outline,
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                    const SizedBox(width: 10),
                    AppButton(
                      label: 'Open',
                      variant: AppButtonVariant.outline,
                      icon: Icons.open_in_new_rounded,
                      onPressed: () async {
                        final result = await notifier.downloadDocument(
                          document.id,
                        );
                        if (result != null) {
                          downloadOrOpenBytes(
                            bytes: Uint8List.fromList(result.bytes),
                            filename: result.filename,
                            mimeType: result.contentType,
                            openInNewTab: true,
                          );
                        } else if (context.mounted) {
                          AppToast.showError(
                            context,
                            'Unable to open document.',
                          );
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    AppButton(
                      label: 'Download',
                      icon: Icons.download_rounded,
                      onPressed: () async {
                        final result = await notifier.downloadDocument(
                          document.id,
                        );
                        if (result != null) {
                          downloadOrOpenBytes(
                            bytes: Uint8List.fromList(result.bytes),
                            filename: result.filename,
                            mimeType: result.contentType,
                          );
                        } else if (context.mounted) {
                          AppToast.showError(
                            context,
                            'Unable to download document.',
                          );
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget _detailRow(String label, String? value, {Widget? trailing}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child:
              trailing ??
              Text(
                value ?? '—',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.charcoal,
                  fontWeight: FontWeight.w500,
                ),
              ),
        ),
      ],
    ),
  );
}

/// Confirms deletion and calls the provided async delete action.
Future<bool> confirmAndDeleteDocument(
  BuildContext context, {
  required VehicleDocumentEntity document,
  required Future<String?> Function() onDelete,
}) async {
  final confirmed = await ConfirmDialog.show(
    context,
    title: 'Delete Document',
    message:
        'Are you sure you want to delete "${document.originalFilename}"? This action cannot be undone.',
    confirmLabel: 'Delete',
    isDestructive: true,
  );
  if (confirmed != true) return false;
  final error = await onDelete();
  if (error == null) {
    if (context.mounted) {
      AppToast.showSuccess(context, 'Document deleted successfully.');
    }
    return true;
  }
  if (context.mounted) {
    AppToast.showError(context, error);
  }
  return false;
}
