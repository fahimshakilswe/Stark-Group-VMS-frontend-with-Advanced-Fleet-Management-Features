import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stark_vms_frontend/core/router/route_names.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';
import 'package:stark_vms_frontend/core/utils/file_download_helper.dart';
import 'package:stark_vms_frontend/core/utils/toast_utils.dart';
import 'package:stark_vms_frontend/core/widgets/app_button.dart';
import 'package:stark_vms_frontend/core/widgets/empty_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/error_state_view.dart';
import 'package:stark_vms_frontend/core/widgets/page_header.dart';
import 'package:stark_vms_frontend/features/documents/domain/entities/vehicle_document_entity.dart';
import 'package:stark_vms_frontend/features/documents/domain/enums/document_enums.dart';
import 'package:stark_vms_frontend/features/documents/presentation/providers/document_expiry_provider.dart';
import 'package:stark_vms_frontend/features/documents/presentation/providers/document_providers.dart';
import 'package:stark_vms_frontend/features/documents/presentation/widgets/document_widgets.dart';
import 'package:stark_vms_frontend/features/mock_data/mock_seed_trigger.dart';
import 'package:stark_vms_frontend/features/vehicles/presentation/widgets/vehicle_pagination_bar.dart';

class DocumentExpiryScreen extends ConsumerWidget {
  const DocumentExpiryScreen({super.key});

  Future<void> _download(
    BuildContext context,
    WidgetRef ref,
    int vehicleId,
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
    final state = ref.watch(documentExpiryListProvider);
    final notifier = ref.read(documentExpiryListProvider.notifier);
    final summary = state.summary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                title: 'Document Expiry Tracking',
                subtitle:
                    'Monitor expired and expiring-soon vehicle documents using backend-computed expiry statuses.',
                breadcrumbs: const [
                  BreadcrumbItem(label: 'Stark Group VMS'),
                  BreadcrumbItem(label: 'Document Expiry'),
                ],
                actions: [
                  AppButton(
                    label: 'Refresh',
                    variant: AppButtonVariant.outline,
                    icon: Icons.refresh_rounded,
                    isLoading: state.isLoading && state.hasLoadedOnce,
                    onPressed: notifier.refresh,
                  ),
                ],
              ),

              // Summary cards
              if (summary != null) ...[
                _buildSummaryGrid(summary, notifier),
                const SizedBox(height: 20),
              ],

              // Tab bar + document type filter
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _tabButton(
                            notifier, state, DocumentExpiryTab.ALL, 'All'),
                        _tabButton(notifier, state,
                            DocumentExpiryTab.EXPIRING_SOON, 'Expiring Soon'),
                        _tabButton(notifier, state, DocumentExpiryTab.EXPIRED,
                            'Expired'),
                        _tabButton(
                            notifier, state, DocumentExpiryTab.VALID, 'Valid'),
                        _tabButton(notifier, state,
                            DocumentExpiryTab.NO_EXPIRY_DATE, 'No Expiry'),
                      ],
                    ),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: state.documentTypeFilter ?? 'ALL',
                        items: [
                          const DropdownMenuItem(
                              value: 'ALL', child: Text('All Document Types')),
                          ...DocumentType.values.map(
                            (t) => DropdownMenuItem(
                              value: t.name,
                              child: Text(t.displayName),
                            ),
                          ),
                        ],
                        onChanged: (v) =>
                            notifier.setDocumentTypeFilter(v == 'ALL' ? null : v),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.charcoal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (state.isInitialLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                )
              else if (state.errorMessage != null && state.documents.isEmpty)
                ErrorStateView(
                  title: 'Failed to load documents',
                  message: state.errorMessage!,
                  onRetry: notifier.refresh,
                )
              else if (state.hasLoadedOnce && state.documents.isEmpty) ...[
                if (!state.hasActiveFilters)
                  MockSeedTrigger(
                    onSeed: (seeder) =>
                        seeder.ensureMockDocumentsForFirstVehicles(),
                    onSeeded: notifier.refresh,
                  ),
                EmptyStateView(
                  icon: Icons.fact_check_outlined,
                  title: 'No documents found',
                  description: state.hasActiveFilters
                      ? 'No documents match the selected filter criteria.'
                      : 'No documents have been uploaded to the system yet.',
                  actionLabel: state.hasActiveFilters ? 'Clear Filters' : null,
                  onAction:
                      state.hasActiveFilters ? notifier.resetFilters : null,
                ),
              ] else ...[
                if (state.isLoading)
                  const LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: AppColors.surfaceSecondary,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.corporateBlue),
                  ),
                ...state.documents.map(
                  (doc) => DocumentListTileCard(
                    document: doc,
                    showVehicleNumber: true,
                    onViewDetails: doc.vehicleNumber != null
                        ? () => context
                            .go(AppRoutes.vehicleDetailPath(doc.vehicleId))
                        : null,
                    onDownload: () =>
                        _download(context, ref, doc.vehicleId, doc.id),
                  ),
                ),
                const SizedBox(height: 8),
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
        ),
      ),
    );
  }

  Widget _buildSummaryGrid(
    DocumentExpirySummaryEntity summary,
    DocumentExpiryListNotifier notifier,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 560
                ? 2
                : 1;
        final cards = [
          _SummaryCard(
            label: 'Expired Documents',
            count: summary.expired,
            color: AppColors.red,
            bg: AppColors.destructiveBackground,
            icon: Icons.error_outline_rounded,
            onTap: () => notifier.setTab(DocumentExpiryTab.EXPIRED),
          ),
          _SummaryCard(
            label: 'Expiring Soon',
            count: summary.expiringSoon,
            color: const Color(0xFFB45309),
            bg: AppColors.warningBackground,
            icon: Icons.warning_amber_rounded,
            subtitle: 'Within ${summary.warningDays} days',
            onTap: () => notifier.setTab(DocumentExpiryTab.EXPIRING_SOON),
          ),
          _SummaryCard(
            label: 'Valid Documents',
            count: summary.valid,
            color: AppColors.green,
            bg: AppColors.successBackground,
            icon: Icons.verified_rounded,
            onTap: () => notifier.setTab(DocumentExpiryTab.VALID),
          ),
          _SummaryCard(
            label: 'Total Documents',
            count: summary.totalDocuments,
            color: AppColors.deepBlue,
            bg: AppColors.infoBackground,
            icon: Icons.description_outlined,
            onTap: () => notifier.setTab(DocumentExpiryTab.ALL),
          ),
        ];
        return GridView.count(
          crossAxisCount: count,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.5,
          children: cards,
        );
      },
    );
  }

  Widget _tabButton(
    DocumentExpiryListNotifier notifier,
    DocumentExpiryListState state,
    DocumentExpiryTab tab,
    String label,
  ) {
    final selected = state.activeTab == tab;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => notifier.setTab(tab),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.corporateBlue : AppColors.softGray,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? AppColors.corporateBlue : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.charcoal,
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color bg;
  final IconData icon;
  final String? subtitle;
  final VoidCallback onTap;

  const _SummaryCard({
    required this.label,
    required this.count,
    required this.color,
    required this.bg,
    required this.icon,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                      height: 1.1,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
