import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/document_provider.dart';
import '../data/document_model.dart';

class DocumentPage extends ConsumerStatefulWidget {
  const DocumentPage({super.key});

  @override
  ConsumerState<DocumentPage> createState() => _DocumentPageState();
}

class _DocumentPageState extends ConsumerState<DocumentPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // First-time load
    Future.microtask(() {
      ref.read(documentProvider.notifier).fetchDocuments(GetDocumentRequest());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final text = value.trim();

    if (text.isEmpty) {
      setState(() => _isSearching = false);
      // Restore from cache, no network
      ref.read(documentProvider.notifier).restoreOriginalDocuments();
      return;
    }

    setState(() => _isSearching = true);

    _debounce = Timer(const Duration(milliseconds: 500), () {
      // filter locally from cached originals
      ref.read(documentProvider.notifier).searchDocuments(text);
    });
  }

  Future<void> _onRefresh() async {
    // Fetch fresh data from API
    await ref
        .read(documentProvider.notifier)
        .fetchDocuments(GetDocumentRequest());
    // If user had a search text, re-apply filter after refresh
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      await ref.read(documentProvider.notifier).searchDocuments(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(documentProvider);

    // Pick the right source for the list
    final list = _isSearching ? state.filteredDocuments : state.documents;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // CupertinoSearchTextField
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: CupertinoSearchTextField(
                controller: _searchController,
                placeholder: 'Search documents',
                onChanged: _onSearchChanged,
                onSubmitted: (value) {
                  setState(() => _isSearching = value.trim().isNotEmpty);
                  ref.read(documentProvider.notifier).searchDocuments(value);
                },
                onSuffixTap: () {
                  _searchController.clear();
                  setState(() => _isSearching = false);
                  ref
                      .read(documentProvider.notifier)
                      .restoreOriginalDocuments();
                },
              ),
            ),

            if (state.isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(minHeight: 2),
              ),

            if (state.error != null)
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(
                  state.error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            if (!state.isLoading && list.isEmpty && state.error == null)
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'No documents available.',
                  style: TextStyle(fontSize: 16),
                ),
              ),

            // List + pull-to-refresh
            if (list.isNotEmpty)
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final doc = list[index];
                      return ListTile(
                        leading: Icon(
                          doc.isDirectory
                              ? Icons.folder
                              : Icons.insert_drive_file,
                        ),
                        title: Text(doc.fileName),
                        subtitle: Text(
                          'Size: ${doc.fileSize} | Modified: ${doc.lastModified}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: () {
                            ref
                                .read(documentProvider.notifier)
                                .downloadDocument(
                                  DowloadDocumentRequest(path: doc.filePath),
                                );
                          },
                        ),
                        onTap: () {
                          // (Optional) open folder / preview
                        },
                      );
                    },
                  ),
                ),
              ),

            if (state.uploadSuccess)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'Upload successful!',
                  style: TextStyle(color: Colors.green),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
