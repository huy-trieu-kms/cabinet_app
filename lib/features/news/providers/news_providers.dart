// features/news/providers/news_providers.dart
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/news_repository.dart';
import '../data/news_models.dart';

/// Repository
final newsRepositoryProvider = Provider<NewsRepository>((ref) {
  return NewsRepository(ref);
});

final newsProvider =
    AsyncNotifierProvider.autoDispose<NewsNotifier, List<News>>(
      NewsNotifier.new,
    );

class NewsNotifier extends AsyncNotifier<List<News>> {
  static const int pageSize = 50;

  bool _hasMore = true;
  bool get hasMore => _hasMore;

  bool _isLoadingMore = false;
  int _skip = 0;

  List<News> _items = [];

  @override
  Future<List<News>> build() async {
    ref.keepAlive();
    // Return current cache so UI can render quickly while you call fetchInitial()
    return _items;
  }

  /// First load (idempotent if already loaded)
  Future<void> fetchInitial() async {
    if (_items.isNotEmpty) {
      state = AsyncData(_items);
      return;
    }
    _resetPaging();
    state = const AsyncLoading();

    final repo = ref.read(newsRepositoryProvider);
    final result = await AsyncValue.guard(
      () => repo.getNews(top: pageSize, skip: _skip),
    );

    final page = result.value?.value ?? <News>[];
    _items = List.of(page);
    _skip = _items.length;
    _hasMore = page.length >= pageSize;

    state = AsyncData(_items);
  }

  /// Infinite scroll
  Future<void> fetchMore() async {
    if (!_hasMore || _isLoadingMore) return;
    _isLoadingMore = true;
    try {
      final repo = ref.read(newsRepositoryProvider);
      final res = await repo.getNews(top: pageSize, skip: _skip);
      final page = res.value; // <<-- uses `value` from your model

      _items.addAll(page);
      _skip += page.length;
      if (page.length < pageSize) _hasMore = false;

      state = AsyncData(List.of(_items));
    } catch (e, st) {
      state = AsyncError(e, st);
    } finally {
      _isLoadingMore = false;
    }
  }

  /// Pull-to-refresh
  Future<void> refresh() async {
    _resetPaging();
    state = const AsyncLoading();

    final repo = ref.read(newsRepositoryProvider);
    final result = await AsyncValue.guard(
      () => repo.getNews(top: pageSize, skip: _skip),
    );

    final page = result.value?.value ?? <News>[];
    _items = List.of(page);
    _skip = _items.length;
    _hasMore = page.length >= pageSize;

    state = AsyncData(_items);
  }

  void _resetPaging() {
    _hasMore = true;
    _isLoadingMore = false;
    _skip = 0;
    _items = [];
  }
}

final newsDetailProvider = AsyncNotifierProvider.autoDispose
    .family<NewsDetailNotifier, News, String>((id) => NewsDetailNotifier(id));

class NewsDetailNotifier extends AsyncNotifier<News> {
  final String id;
  NewsDetailNotifier(this.id);

  @override
  Future<News> build() async {
    ref.keepAlive();
    return _fetch();
  }

  Future<News> _fetch() async {
    final repo = ref.read(newsRepositoryProvider);
    return repo.getNewsDetail(id);
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }
}
