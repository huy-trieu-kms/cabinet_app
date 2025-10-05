import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/document_model.dart';
import '../data/document_repository.dart';

// State class for document features
class DocumentState {
  final List<Document> documents;
  final bool isLoading;
  final String? error;
  final String? downloadUrl;
  final bool uploadSuccess;
  final List<Document> filteredDocuments;

  DocumentState({
    this.documents = const [],
    this.isLoading = false,
    this.error,
    this.downloadUrl,
    this.uploadSuccess = false,
    this.filteredDocuments = const [],
  });

  DocumentState copyWith({
    List<Document>? documents,
    bool? isLoading,
    String? error,
    String? downloadUrl,
    bool? uploadSuccess,
    List<Document>? filteredDocuments,
  }) {
    return DocumentState(
      documents: documents ?? this.documents,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      downloadUrl: downloadUrl,
      uploadSuccess: uploadSuccess ?? this.uploadSuccess,
      filteredDocuments: filteredDocuments ?? this.filteredDocuments,
    );
  }
}

class DocumentProvider extends Notifier<DocumentState> {
  late final DocumentRepository repository;
  List<Document> _originalDocuments = [];

  @override
  DocumentState build() {
    repository = DocumentRepository(ref);
    return DocumentState();
  }

  Future<void> fetchDocuments(GetDocumentRequest req) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final docs = await repository.fetchDocuments(req);
      _originalDocuments = docs;
      state = state.copyWith(
        documents: docs,
        filteredDocuments: docs, // keep filtered in sync initially
        isLoading: false,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> searchDocuments(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      restoreOriginalDocuments();
      return;
    }
    final results = _originalDocuments
        .where((doc) => doc.fileName.toLowerCase().contains(q))
        .toList();
    state = state.copyWith(filteredDocuments: results);
  }

  void restoreOriginalDocuments() {
    state = state.copyWith(filteredDocuments: _originalDocuments);
  }

  Future<void> uploadDocument(UploadDocumentRequest req) async {
    state = state.copyWith(isLoading: true, error: null, uploadSuccess: false);
    try {
      final res = await repository.uploadDocumentMultipart(req);
      state = state.copyWith(isLoading: false, uploadSuccess: res.isSuccessful);
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
        uploadSuccess: false,
      );
    }
  }

  Future<void> downloadDocument(DowloadDocumentRequest req) async {
    state = state.copyWith(isLoading: true, error: null, downloadUrl: null);
    try {
      final res = await repository.downloadDocument(req);
      state = state.copyWith(isLoading: false, downloadUrl: res.resultObj);
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
        downloadUrl: null,
      );
    }
  }
}

final documentProvider = NotifierProvider<DocumentProvider, DocumentState>(
  DocumentProvider.new,
);
