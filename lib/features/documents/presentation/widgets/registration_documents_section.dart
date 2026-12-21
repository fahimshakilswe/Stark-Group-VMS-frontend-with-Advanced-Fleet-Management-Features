import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/utils/file_picker_helper.dart';
import 'package:stark_vms_frontend/core/utils/formatters.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/features/documents/domain/enums/document_enums.dart';
import 'package:stark_vms_frontend/features/documents/domain/utils/document_file_utils.dart';
import 'package:stark_vms_frontend/features/documents/presentation/providers/registration_documents_provider.dart';

/// Data returned by the staged-document dialog.
class _DocumentDraft {
  final DocumentType documentType;
  final PickedFileData file;
  final DateTime? issueDate;
  final DateTime? expiryDate;

  const _DocumentDraft({
    required this.documentType,
    required this.file,
    this.issueDate,
    this.expiryDate,
  });
}

/// Section shown on the Register Vehicle screen allowing documents to be
/// attached and uploaded immediately after the vehicle is created.
class RegistrationDocumentsSection extends ConsumerWidget {
  const RegistrationDocumentsSection({super.key});

  Future<void> _openAddDialog(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(registrationDocumentsProvider.notifier);
    final draft = await showDialog<_DocumentDraft>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _AddDocumentDialog(),
    );
    if (draft == null || !context.mounted) return;
    final error = notifier.addDocument(
      documentType: draft.documentType,
      file: draft.file,
      issueDate: draft.issueDate,
      expiryDate: draft.expiryDate,
    );
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrationDocumentsProvider);
    final notifier = ref.read(registrationDocumentsProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vehicle Documents',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepBlue,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Attach registration, tax token, insurance or fitness documents. They will be uploaded after the vehicle is registered.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
              AppButton(
                label: 'Add Document',
                icon: Icons.upload_file_rounded,
                size: AppButtonSize.sm,
                onPressed: state.isUploading
                    ? null
                    : () => _openAddDialog(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (state.isUploading) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 7,
                value: state.progress > 0 ? state.progress : null,
                backgroundColor: AppColors.surfaceSecondary,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.corporateBlue,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              state.progress > 0
                  ? 'Uploading documents... ${(state.progress * 100).clamp(0, 100).toStringAsFixed(0)}% (${state.uploadedCount}/${state.documents.length})'
                  : 'Uploading documents...',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (!state.hasDocuments && !state.isUploading)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.softGray,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  Icon(Icons.folder_open_outlined,
                      color: AppColors.textSecondary, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'No documents attached yet. You can also upload documents later from the Edit Vehicle page.',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            )
          else
            ...state.documents.map(
              (doc) => _PendingDocumentCard(
                document: doc,
                enabled: !state.isUploading,
                onRemove: () => notifier.removeDocument(doc.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _PendingDocumentCard extends StatelessWidget {
  final PendingVehicleDocument document;
  final bool enabled;
  final VoidCallback onRemove;

  const _PendingDocumentCard({
    required this.document,
    required this.enabled,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.softGray,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.infoBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.infoBorder),
            ),
            child: const Icon(Icons.description_outlined,
                size: 18, color: AppColors.deepBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.documentType.displayName,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${document.filename} • ${Formatters.formatFileSize(document.fileSize)}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  'Issue: ${Formatters.formatDisplayDateValue(document.issueDate)}  •  Expiry: ${Formatters.formatDisplayDateValue(document.expiryDate)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, size: 19),
            tooltip: 'Remove document',
            color: AppColors.red,
            onPressed: enabled ? onRemove : null,
          ),
        ],
      ),
    );
  }
}

class _AddDocumentDialog extends StatefulWidget {
  const _AddDocumentDialog();

  @override
  State<_AddDocumentDialog> createState() => _AddDocumentDialogState();
}

class _AddDocumentDialogState extends State<_AddDocumentDialog> {
  DocumentType _documentType = DocumentType.REGISTRATION;
  DateTime? _issueDate;
  DateTime? _expiryDate;
  PickedFileData? _pickedFile;
  String? _fileError;
  String? _dateError;
  bool _picking = false;

  Future<void> _pickFile() async {
    if (_picking) return;
    _picking = true;
    try {
      final file = await pickFileFromDevice(accept: '.pdf,.jpg,.jpeg,.png');
      if (!mounted || file == null) return;
      final error = validatePickedFile(file);
      setState(() {
        _pickedFile = error == null ? file : null;
        _fileError = error;
      });
    } finally {
      _picking = false;
    }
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
      _dateError = validateDocumentDates(_issueDate, _expiryDate);
    });
  }

  void _submit() {
    final fileError = validatePickedFile(_pickedFile);
    final dateError = validateDocumentDates(_issueDate, _expiryDate);
    if (fileError != null || dateError != null) {
      setState(() {
        _fileError = fileError;
        _dateError = dateError;
      });
      return;
    }
    Navigator.of(context).pop(
      _DocumentDraft(
        documentType: _documentType,
        file: _pickedFile!,
        issueDate: _issueDate,
        expiryDate: _expiryDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.upload_file_rounded,
                      color: AppColors.deepBlue, size: 22),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Add Vehicle Document',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepBlue,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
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
                onChanged: (value) {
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
                onTap: _pickFile,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.softGray,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          _fileError != null ? AppColors.red : AppColors.border,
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
                                        _pickedFile!.size),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      if (_pickedFile != null)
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
                      onClear: () => setState(() {
                        _issueDate = null;
                        _dateError = validateDocumentDates(
                            _issueDate, _expiryDate);
                      }),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildDateField(
                      label: 'Expiry Date',
                      value: _expiryDate,
                      onPick: () => _pickDate(isIssue: false),
                      onClear: () => setState(() {
                        _expiryDate = null;
                        _dateError = validateDocumentDates(
                            _issueDate, _expiryDate);
                      }),
                    ),
                  ),
                ],
              ),
              if (_dateError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _dateError!,
                  style: const TextStyle(
                    color: AppColors.red,
                    fontSize: 12.5,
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
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  AppButton(
                    label: 'Add Document',
                    icon: Icons.add_rounded,
                    onPressed: _submit,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? value,
    required VoidCallback onPick,
    required VoidCallback onClear,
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
                const Icon(Icons.calendar_today_outlined,
                    size: 16, color: AppColors.textSecondary),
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
                if (value != null)
                  GestureDetector(
                    onTap: onClear,
                    child: const Icon(Icons.close_rounded,
                        size: 16, color: AppColors.textMuted),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
