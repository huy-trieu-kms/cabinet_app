import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diacritic/diacritic.dart'; // ← NEW

import '../../../core/constants/string.dart';
import '../providers/news_providers.dart';
import 'widgets/news_item.dart';
import 'widgets/news_skeleton.dart';

String _norm(String s) => removeDiacritics(s).toLowerCase().trim();

class NewsPage extends ConsumerStatefulWidget {
  const NewsPage({super.key});

  @override
  ConsumerState<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends ConsumerState<NewsPage> {
  String _query = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(newsProvider.notifier).fetchInitial());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _query = value);
    });
  }

  Future<void> _onRefresh() => ref.read(newsProvider.notifier).refresh();

  Widget _searchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: CupertinoSearchTextField(
        placeholder: AppStrings.searchHint,
        onChanged: _onSearchChanged,
        onSubmitted: _onSearchChanged,
        backgroundColor: CupertinoColors.systemGrey6.withOpacity(0.9),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(newsProvider);
    final vm = ref.read(newsProvider.notifier);

    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: Theme.of(context).colorScheme.primary,
      child: async.when(
        loading: () => const NewsSkeleton.list(),
        error: (e, _) => CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _searchBar(context)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(vertical: 80),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Theme.of(context).colorScheme.error,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text('Không tải được tin: $e'),
                  ],
                ),
              ),
            ),
          ],
        ),
        data: (items) {
          // TITLE-ONLY, accent-insensitive filter  ← UPDATED
          final q = _norm(_query);
          final filtered = q.isEmpty
              ? items
              : items.where((n) => _norm(n.title).contains(q)).toList();

          if (items.isEmpty) return const NewsSkeleton.list();

          return NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.pixels >= n.metrics.maxScrollExtent - 120 &&
                  vm.hasMore) {
                vm.fetchMore();
              }
              return false;
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _searchBar(context)),
                if (filtered.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(child: Text(AppStrings.noNews)),
                    ),
                  )
                else
                  SliverList.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 0),
                    itemBuilder: (ctx, i) => NewsItem(item: filtered[i]),
                  ),
                if (vm.hasMore)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
              ],
            ),
          );
        },
      ),
    );
  }
}
