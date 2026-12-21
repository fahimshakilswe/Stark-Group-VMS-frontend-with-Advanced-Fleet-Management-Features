import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/utils/file_download_helper.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/core/widgets/empty_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/error_state_view.dart';
import 'package:stark_vms_frontend/features/documents/domain/enums/document_enums.dart';
import 'package:stark_vms_frontend/features/documents/presentation/providers/document_providers.dart';
import 'package:stark_vms_frontend/features/documents/presentation/widgets/document_widgets.dart';
import 'package:stark_vms_frontend/features/mock_data/mock_seed_trigger.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/widgets/vehicle_pagination_bar.dart';

/// Section displaying documents, expiry summaries and document actions.
///
/// On the vehicle details screen it runs in read-only mode (`manageable: false`)
/// showing details/downloads plus an Edit Vehicle shortcut; on the edit vehicle
/// screen full upload/delete management is available.
class VehicleDocumentsSection extends ConsumerWidget {
  final int vehicleId;
  final bool manageable;
  final VoidCallback? onEditVehicle;

  const VehicleDocumentsSection({
    super.key,
    required this.vehicleId,
    this.manageable = true,
    this.onEditVehicle,
  });

  Future<void> _handleDelete(
    BuildContext context,
    WidgetRef ref,
    int documentId,
  ) async {
    final notifier = ref.read(vehicleDocumentsProvider(vehicleId).notifier);
    final doc = ref
        .read(vehicleDocumentsProvider(vehicleId))
        .documents
        .where((d) => d.id == documentId)
        .firstOrNull;
    if (doc == null) return;
    await confirmAndDeleteDocument(
      context,
      document: doc,
      onDelete: () => notifier.deleteDocument(documentId),
    );
  }

  Future<void> _handleDownload(
    BuildContext context,
    WidgetRef ref,
    int documentId,
  ) async {
    final notifier = ref.read(vehicleDocumentsProvider(vehicleId).notifier);
    final result = await notifier.downloadDocument(documentId);
    if (result != null) {
      downloadOrOpenBytes(
        bytes: Uint8List.fromList(result.bytes),
        filename: result.filename,
        mimeType: result.contentType,
      );
    } else if (context.mounted) {
      AppToast.showError(context, 'Unable to download document.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vehicleDocumentsProvider(vehicleId));
    final notifier = ref.read(vehicleDocumentsProvider(vehicleId).notifier);
    final summary = state.expirySummary;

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
          MockSeedTrigger(
            onSeed: (seeder) => seeder.ensureMockDocumentsForVehicle(vehicleId),
            onSeeded: notifier.refresh,
          ),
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
                    'Registration, tax token, insurance, fitness certificate and other files',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    label: 'Refresh',
                    variant: AppButtonVariant.outline,
                    size: AppButtonSize.sm,
                    icon: Icons.refresh_rounded,
                    isLoading: state.isLoading && state.hasLoadedOnce,
                    onPressed: notifier.refresh,
                  ),
                  const SizedBox(width: 8),
                  if (manageable)
                    AppButton(
                      label: 'Upload Document',
                      icon: Icons.upload_file_rounded,
                      size: AppButtonSize.sm,
                      onPressed: () async {
                        final uploaded = await showDocumentUploadDialog(
                          context,
                          vehicleId: vehicleId,
                        );
                        if (uploaded == true && context.mounted) {
                          AppToast.showSuccess(
                              context, 'Document uploaded successfully.');
                        }
                      },
                    )
                  else if (onEditVehicle != null)
                    AppButton(
                      label: 'Edit Vehicle',
                      icon: Icons.edit_outlined,
                      size: AppButtonSize.sm,
                      onPressed: onEditVehicle,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Expiry summary strip
          if (summary != null) ...[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _summaryChip('Valid', summary.valid, AppColors.green,
                    AppColors.successBackground, AppColors.successBorder),
                _summaryChip('Expiring Soon', summary.expiringSoon,
                    const Color(0xFFB45309), AppColors.warningBackground,
                    AppColors.warningBorder),
                _summaryChip('Expired', summary.expired, AppColors.red,
                    AppColors.destructiveBackground, AppColors.destructiveBorder),
                _summaryChip('No Expiry', summary.noExpiryDate,
                    AppColors.textSecondary, AppColors.surfaceSecondary,
                    AppColors.border),
              ],
            ),
            const SizedBox(height: 14),
          ],

          // Filters
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _filterDropdown(
                value: state.documentTypeFilter ?? 'ALL',
                items: [
                  const DropdownMenuItem(value: 'ALL', child: Text('All Types')),
                  ...DocumentType.values.map(
                    (t) => DropdownMenuItem(
                      value: t.name,
                      child: Text(t.displayName),
                    ),
                  ),
                ],
                onChanged: (v) =>
                    notifier.setDocumentTypeFilter(v == 'ALL' ? null : v),
              ),
              _filterDropdown(
                value: state.expiryStatusFilter ?? 'ALL',
                items: [
                  const DropdownMenuItem(
                      value: 'ALL', child: Text('All Expiry Statuses')),
                  ...DocumentExpiryStatus.values.map(
                    (s) => DropdownMenuItem(
                      value: s.name,
                      child: Text(s.displayName),
                    ),
                  ),
                ],
                onChanged: (v) =>
                    notifier.setExpiryStatusFilter(v == 'ALL' ? null : v),
              ),
              if (state.hasActiveFilters)
                TextButton.icon(
                  onPressed: notifier.resetFilters,
                  icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                  label: const Text('Clear'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.red),
                ),
            ],
          ),
          const SizedBox(height: 16),

          if (state.isInitialLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
            )
          else if (state.errorMessage != null && state.documents.isEmpty)
            ErrorStateView(
              title: 'Failed to load documents',
              message: state.errorMessage!,
              onRetry: notifier.refresh,
            )
          else if (state.hasLoadedOnce && state.documents.isEmpty)
            EmptyStateView(
              icon: Icons.folder_open_outlined,
              title: 'No documents found',
              description: state.hasActiveFilters
                  ? 'No documents match the selected filters.'
                  : 'Upload registration, insurance, tax token or other documents for this vehicle.',
              actionLabel: state.hasActiveFilters ? 'Clear Filters' : null,
              onAction: state.hasActiveFilters ? notifier.resetFilters : null,
            )
          else ...[
            if (state.isLoading)
              const LinearProgressIndicator(
                minHeight: 3,
                backgroundColor: AppColors.surfaceSecondary,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.corporateBlue),
              ),
            ...state.documents.map(
              (doc) => DocumentListTileCard(
                document: doc,
                isBusy: state.isMutating,
                onViewDetails: () => showDocumentDetailsDialog(
                  context,
                  vehicleId: vehicleId,
                  document: doc,
                  notifier: notifier,
                ),
                onDownload: () => _handleDownload(context, ref, doc.id),
                onDelete: manageable
                    ? () => _handleDelete(context, ref, doc.id)
                    : null,
              ),
            ),
            if (state.totalPages > 1 || state.totalElements > state.pageSize)
              VehiclePaginationBar(
                startItem: state.startItem,
                endItem: state.endItem,
                totalElements: state.totalElements,
                displayPage: state.displayPage,
                displayTotalPages: state.displayTotalPages,
                canGoPrevious: state.canGoPrevious,
                canGoNext: state.canGoNext,
                isLoading: state.isLoading,
                onPrevious: notifier.previousPage,
                onNext: notifier.nextPage,
                itemUnitSingular: 'document',
              ),
          ],
        ],
      ),
    );
  }

  Widget _summaryChip(
    String label,
    int count,
    Color fg,
    Color bg,
    Color border,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterDropdown({
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.any((i) => i.value == value) ? value : 'ALL',
          items: items,
          onChanged: onChanged,
          icon: const Icon(Icons.arrow_drop_down, size: 20),
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AppColors.charcoal,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
