// features/news/presentation/widgets/news_item_list.dart
import 'package:flutter/material.dart';
import '../../data/news_models.dart';
import 'news_item.dart';

class NewsItemList extends StatelessWidget {
  final List<News> items;
  final bool hasMore;
  final VoidCallback onEndReached;
  final bool alwaysScrollable; // <—

  const NewsItemList({
    super.key,
    required this.items,
    required this.hasMore,
    required this.onEndReached,
    this.alwaysScrollable = false, // <—
  });

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 120 && hasMore) {
          onEndReached();
        }
        return false;
      },
      child: ListView.separated(
        physics: alwaysScrollable
            ? const AlwaysScrollableScrollPhysics()
            : null,
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        itemCount: items.length + (hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 0),
        itemBuilder: (context, index) {
          if (index == items.length) {
            // footer loader when loading more
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return NewsItem(item: items[index]);
        },
      ),
    );
  }
}
