import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stark_vms_frontend/core/error/failures.dart';
import 'package:stark_vms_frontend/core/network/dio_client.dart';
import 'package:stark_vms_frontend/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:stark_vms_frontend/features/documents/data/datasources/document_api_service.dart';
import 'package:stark_vms_frontend/features/documents/data/datasources/document_remote_datasource.dart';
import 'package:stark_vms_frontend/features/documents/data/repositories/document_repository_impl.dart';
import 'package:stark_vms_frontend/features/documents/domain/entities/vehicle_document_entity.dart';
import 'package:stark_vms_frontend/features/documents/domain/repositories/document_repository.dart';

final documentApiServiceProvider = Provider<DocumentApiService>((ref) {
  return DocumentApiService(ref.watch(dioProvider));
});

final documentRemoteDataSourceProvider = Provider<DocumentRemoteDataSource>((ref) {
  final apiService = ref.watch(documentApiServiceProvider);
  final dio = ref.watch(dioProvider);
  return DocumentRemoteDataSourceImpl(apiService, dio);
});

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return DocumentRepositoryImpl(ref.watch(documentRemoteDataSourceProvider));
});

/// State for a vehicle's documents page.
class VehicleDocumentsState {
  final List<VehicleDocumentEntity> documents;
  final DocumentExpirySummaryEntity? expirySummary;
  final int currentPage;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool isLast;
  final bool isLoading;
  final bool isUploading;
  final double uploadProgress;
  final bool isMutating;
  final bool hasLoadedOnce;
  final String? errorMessage;
  final String? documentTypeFilter;
  final String? expiryStatusFilter;

  const VehicleDocumentsState({
    this.documents = const [],
    this.expirySummary,
    this.currentPage = 0,
    this.pageSize = 10,
    this.totalElements = 0,
    this.totalPages = 0,
    this.isLast = true,
    this.isLoading = false,
    this.isUploading = false,
    this.uploadProgress = 0,
    this.isMutating = false,
    this.hasLoadedOnce = false,
    this.errorMessage,
    this.documentTypeFilter,
    this.expiryStatusFilter,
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
      documentTypeFilter != null || expiryStatusFilter != null;

  VehicleDocumentsState copyWith({
    List<VehicleDocumentEntity>? documents,
    DocumentExpirySummaryEntity? expirySummary,
    int? currentPage,
    int? pageSize,
    int? totalElements,
    int? totalPages,
    bool? isLast,
    bool? isLoading,
    bool? isUploading,
    double? uploadProgress,
    bool? isMutating,
    bool? hasLoadedOnce,
    String? errorMessage,
    bool clearError = false,
    String? Function()? documentTypeFilter,
    String? Function()? expiryStatusFilter,
  }) {
    return VehicleDocumentsState(
      documents: documents ?? this.documents,
      expirySummary: expirySummary ?? this.expirySummary,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      isLast: isLast ?? this.isLast,
      isLoading: isLoading ?? this.isLoading,
      isUploading: isUploading ?? this.isUploading,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      isMutating: isMutating ?? this.isMutating,
      hasLoadedOnce: hasLoadedOnce ?? this.hasLoadedOnce,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      documentTypeFilter: documentTypeFilter != null
          ? documentTypeFilter()
          : this.documentTypeFilter,
      expiryStatusFilter: expiryStatusFilter != null
          ? expiryStatusFilter()
          : this.expiryStatusFilter,
    );
  }
}

final vehicleDocumentsProvider = NotifierProvider.autoDispose
    .family<VehicleDocumentsNotifier, VehicleDocumentsState, int>(
  VehicleDocumentsNotifier.new,
);

class VehicleDocumentsNotifier extends Notifier<VehicleDocumentsState> {
  VehicleDocumentsNotifier(this.vehicleId);

  final int vehicleId;
  int _requestSeq = 0;

  @override
  VehicleDocumentsState build() {
    Future.microtask(() {
      if (ref.mounted && _requestSeq == 0) loadPage(0);
    });
    return const VehicleDocumentsState(isLoading: true);
  }

  Future<void> loadPage(int page) async {
    if (!ref.mounted) return;
    final safePage = page < 0 ? 0 : page;
    final reqId = ++_requestSeq;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(documentRepositoryProvider);
      final results = await Future.wait([
        repo.getVehicleDocuments(
          vehicleId,
          documentType: state.documentTypeFilter,
          expiryStatus: state.expiryStatusFilter,
          page: safePage,
          size: state.pageSize,
        ),
        repo.getVehicleExpirySummary(vehicleId),
      ]);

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
        expirySummary: summary,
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

  Future<void> refresh() => loadPage(state.currentPage);

  void nextPage() {
    if (!state.canGoNext) return;
    loadPage(state.currentPage + 1);
  }

  void previousPage() {
    if (!state.canGoPrevious) return;
    loadPage(state.currentPage - 1);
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

  void setExpiryStatusFilter(String? status) {
    final clean = (status == null || status == 'ALL' || status.isEmpty)
        ? null
        : status;
    if (clean == state.expiryStatusFilter) return;
    state = state.copyWith(
      expiryStatusFilter: () => clean,
      currentPage: 0,
    );
    loadPage(0);
  }

  void resetFilters() {
    state = state.copyWith(
      documentTypeFilter: () => null,
      expiryStatusFilter: () => null,
      currentPage: 0,
    );
    loadPage(0);
  }

  /// Uploads a new document with send-progress feedback and duplicate guard.
  Future<String?> uploadDocument({
    required String documentType,
    String? issueDate,
    String? expiryDate,
    required String filename,
    required Uint8List bytes,
    required String contentType,
  }) async {
    if (!ref.mounted) return 'Screen is no longer active.';
    if (state.isUploading) return 'An upload is already in progress.';
    state = state.copyWith(
      isUploading: true,
      uploadProgress: 0,
      clearError: true,
    );
    try {
      final repo = ref.read(documentRepositoryProvider);
      await repo.uploadDocument(
        vehicleId: vehicleId,
        documentType: documentType,
        issueDate: issueDate,
        expiryDate: expiryDate,
        filename: filename,
        bytes: bytes,
        contentType: contentType,
        onProgress: (sent, total) {
          if (ref.mounted && total > 0) {
            state = state.copyWith(uploadProgress: sent / total);
          }
        },
      );
      if (!ref.mounted) return null;
      state = state.copyWith(isUploading: false, uploadProgress: 0);
      ref.invalidate(dashboardSummaryProvider);
      await loadPage(0);
      return null;
    } on Failure catch (f) {
      if (ref.mounted) {
        state = state.copyWith(
          isUploading: false,
          uploadProgress: 0,
          errorMessage: f.message,
        );
      }
      return f.message;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(
          isUploading: false,
          uploadProgress: 0,
          errorMessage: 'Failed to upload document.',
        );
      }
      return 'Failed to upload document.';
    }
  }

  Future<String?> updateDocument(
    int documentId, {
    String? documentType,
    String? issueDate,
    String? expiryDate,
    String? status,
  }) async {
    if (!ref.mounted) return 'Screen is no longer active.';
    if (state.isMutating) return 'Another operation is in progress.';
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      final repo = ref.read(documentRepositoryProvider);
      await repo.updateDocument(
        vehicleId: vehicleId,
        documentId: documentId,
        documentType: documentType,
        issueDate: issueDate,
        expiryDate: expiryDate,
        status: status,
      );
      if (!ref.mounted) return null;
      state = state.copyWith(isMutating: false);
      ref.invalidate(dashboardSummaryProvider);
      await refresh();
      return null;
    } on Failure catch (f) {
      if (ref.mounted) {
        state = state.copyWith(isMutating: false, errorMessage: f.message);
      }
      return f.message;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(
          isMutating: false,
          errorMessage: 'Failed to update document.',
        );
      }
      return 'Failed to update document.';
    }
  }

  Future<String?> deleteDocument(int documentId) async {
    if (!ref.mounted) return 'Screen is no longer active.';
    if (state.isMutating) return 'Another operation is in progress.';
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      final repo = ref.read(documentRepositoryProvider);
      await repo.deleteDocument(vehicleId, documentId);
      if (!ref.mounted) return null;
      state = state.copyWith(isMutating: false);
      ref.invalidate(dashboardSummaryProvider);
      if (state.documents.length <= 1 && state.currentPage > 0) {
        await loadPage(state.currentPage - 1);
      } else {
        await refresh();
      }
      return null;
    } on Failure catch (f) {
      if (ref.mounted) {
        state = state.copyWith(isMutating: false, errorMessage: f.message);
      }
      return f.message;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(
          isMutating: false,
          errorMessage: 'Failed to delete document.',
        );
      }
      return 'Failed to delete document.';
    }
  }

  Future<DownloadedDocumentEntity?> downloadDocument(int documentId) async {
    try {
      final repo = ref.read(documentRepositoryProvider);
      return await repo.downloadDocument(vehicleId, documentId);
    } on Failure catch (f) {
      if (ref.mounted) {
        state = state.copyWith(errorMessage: f.message);
      }
      return null;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(errorMessage: 'Failed to download document.');
      }
      return null;
    }
  }
}
