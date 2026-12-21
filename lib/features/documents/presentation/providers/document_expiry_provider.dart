// ignore_for_file: constant_identifier_names

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/error/failures.dart';
import 'package:stark_vms_frontend/features/documents/domain/entities/vehicle_document_entity.dart';
import 'package:stark_vms_frontend/features/documents/presentation/providers/document_providers.dart';

enum DocumentExpiryTab { ALL, EXPIRING_SOON, EXPIRED, VALID, NO_EXPIRY_DATE }

class DocumentExpiryListState {
  final List<VehicleDocumentEntity> documents;
  final DocumentExpirySummaryEntity? summary;
  final DocumentExpiryTab activeTab;
  final String? documentTypeFilter;
  final int currentPage;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool isLast;
  final bool isLoading;
  final bool hasLoadedOnce;
  final String? errorMessage;

  const DocumentExpiryListState({
    this.documents = const [],
    this.summary,
    this.activeTab = DocumentExpiryTab.ALL,
    this.documentTypeFilter,
    this.currentPage = 0,
    this.pageSize = 10,
    this.totalElements = 0,
    this.totalPages = 0,
    this.isLast = true,
    this.isLoading = false,
    this.hasLoadedOnce = false,
    this.errorMessage,
  });

  bool get isInitialLoading => isLoading && !hasLoadedOnce;

  int get startItem =>
      (totalElements == 0 || documents.isEmpty) ? 0 : (currentPage * pageSize) + 1;
  int get endItem => (totalElements == 0 || documents.isEmpty)
      ? 0
      : (currentPage * pageSize) + documents.length;
  int get displayPage => currentPage + 1;
  int get displayTotalPages => totalPages > 0 ? totalPages : 1;
  bool get canGoPrevious => !isLoading && currentPage > 0;
  bool get canGoNext => !isLoading && !isLast && (currentPage + 1 < totalPages);
  bool get hasActiveFilters =>
      activeTab != DocumentExpiryTab.ALL || documentTypeFilter != null;

  DocumentExpiryListState copyWith({
    List<VehicleDocumentEntity>? documents,
    DocumentExpirySummaryEntity? summary,
    DocumentExpiryTab? activeTab,
    String? Function()? documentTypeFilter,
    int? currentPage,
    int? pageSize,
    int? totalElements,
    int? totalPages,
    bool? isLast,
    bool? isLoading,
    bool? hasLoadedOnce,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DocumentExpiryListState(
      documents: documents ?? this.documents,
      summary: summary ?? this.summary,
      activeTab: activeTab ?? this.activeTab,
      documentTypeFilter: documentTypeFilter != null
          ? documentTypeFilter()
          : this.documentTypeFilter,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      isLast: isLast ?? this.isLast,
      isLoading: isLoading ?? this.isLoading,
      hasLoadedOnce: hasLoadedOnce ?? this.hasLoadedOnce,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final documentExpiryListProvider =
    NotifierProvider<DocumentExpiryListNotifier, DocumentExpiryListState>(
  DocumentExpiryListNotifier.new,
);

class DocumentExpiryListNotifier extends Notifier<DocumentExpiryListState> {
  int _requestSeq = 0;

  @override
  DocumentExpiryListState build() {
    // Only re-run the initial load when this notifier mounts; never rebuild
    // from invalidation while a page request is already in flight.
    Future.microtask(() {
      if (ref.mounted && _requestSeq == 0) loadPage(0);
    });
    return const DocumentExpiryListState(isLoading: true);
  }

  Future<void> loadPage(int page) async {
    if (!ref.mounted) return;
    final safePage = page < 0 ? 0 : page;
    final reqId = ++_requestSeq;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final repo = ref.read(documentRepositoryProvider);
      final summaryFuture = repo.getGlobalExpirySummary();

      Future<VehicleDocumentPageEntity> pageFuture;
      switch (state.activeTab) {
        case DocumentExpiryTab.EXPIRING_SOON:
          pageFuture = repo.getExpiringSoonDocuments(
            documentType: state.documentTypeFilter,
            page: safePage,
            size: state.pageSize,
          );
          break;
        case DocumentExpiryTab.EXPIRED:
          pageFuture = repo.getExpiredDocuments(
            documentType: state.documentTypeFilter,
            page: safePage,
            size: state.pageSize,
          );
          break;
        case DocumentExpiryTab.VALID:
          pageFuture = repo.getDocuments(
            documentType: state.documentTypeFilter,
            expiryStatus: 'VALID',
            page: safePage,
            size: state.pageSize,
          );
          break;
        case DocumentExpiryTab.NO_EXPIRY_DATE:
          pageFuture = repo.getDocuments(
            documentType: state.documentTypeFilter,
            expiryStatus: 'NO_EXPIRY_DATE',
            page: safePage,
            size: state.pageSize,
          );
          break;
        case DocumentExpiryTab.ALL:
          pageFuture = repo.getDocuments(
            documentType: state.documentTypeFilter,
            page: safePage,
            size: state.pageSize,
          );
          break;
      }

      final results = await Future.wait([pageFuture, summaryFuture]);
      if (!ref.mounted || reqId != _requestSeq) return;

      final pageData = results[0] as VehicleDocumentPageEntity;
      final summary = results[1] as DocumentExpirySummaryEntity;

      if (safePage > 0 &&
          pageData.content.isEmpty &&
          pageData.totalElements > 0) {
        final fallback =
            (pageData.totalPages > 0 ? pageData.totalPages - 1 : safePage - 1)
                .clamp(0, safePage - 1);
        await loadPage(fallback);
        return;
      }

      state = state.copyWith(
        documents: pageData.content,
        summary: summary,
        currentPage: pageData.pageNumber,
        totalElements: pageData.totalElements,
        totalPages: pageData.totalPages,
        isLast: pageData.isLast,
        isLoading: false,
        hasLoadedOnce: true,
        clearError: true,
      );
    } on Failure catch (f) {
      if (!ref.mounted || reqId != _requestSeq) return;
      state = state.copyWith(
        isLoading: false,
        hasLoadedOnce: true,
        errorMessage: f.message,
      );
    } catch (e) {
      if (!ref.mounted || reqId != _requestSeq) return;
      state = state.copyWith(
        isLoading: false,
        hasLoadedOnce: true,
        errorMessage: 'Failed to load documents.',
      );
    }
  }

  void setTab(DocumentExpiryTab tab) {
    if (state.activeTab == tab) return;
    state = state.copyWith(activeTab: tab, currentPage: 0);
    loadPage(0);
  }

  void setDocumentTypeFilter(String? type) {
    final clean = (type == null || type == 'ALL' || type.isEmpty) ? null : type;
    if (clean == state.documentTypeFilter) return;
    state = state.copyWith(
      documentTypeFilter: () => clean,
      currentPage: 0,
    );
    loadPage(0);
  }

  void resetFilters() {
    state = state.copyWith(
      activeTab: DocumentExpiryTab.ALL,
      documentTypeFilter: () => null,
      currentPage: 0,
    );
    loadPage(0);
  }

  Future<void> refresh() => loadPage(state.currentPage);

  void nextPage() {
    if (!state.canGoNext) return;
    loadPage(state.currentPage + 1);
  }

  void previousPage() {
    if (!state.canGoPrevious) return;
    loadPage(state.currentPage - 1);
  }
}
