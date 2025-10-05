import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../../core/constants/string.dart';
import '../../../core/utils/text_utils.dart';
import '../../../widgets/secondary_scaffold.dart';
import '../providers/news_providers.dart';
import 'widgets/news_skeleton.dart';

class NewsDetailPage extends ConsumerWidget {
  final String newsId;
  const NewsDetailPage({super.key, required this.newsId});

  String _fmt(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/'
      '${dt.month.toString().padLeft(2, '0')}/'
      '${dt.year}  '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(newsDetailProvider(newsId));
    final notifier = ref.read(newsDetailProvider(newsId).notifier);

    return SecondaryScaffold(
      title: AppStrings.newsDetailTitle,
      onBack: () => Navigator.of(context).pop(),
      // keep pull to refresh
      child: RefreshIndicator(
        onRefresh: notifier.reload,
        child: async.when(
          loading: () => const NewsSkeleton.detail(),
          error: (e, _) => ListView(
            children: [
              const SizedBox(height: 80),
              Icon(
                Icons.error_outline,
                color: Theme.of(context).colorScheme.error,
                size: 32,
              ),
              const SizedBox(height: 8),
              Center(child: Text('${AppStrings.newsLoadError}: $e')),
            ],
          ),
          data: (news) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                news.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.schedule, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    _fmt(news.createdDate),
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Body: HTML vs plain text
              if (looksLikeHtml(news.body))
                Html(
                  data: news.body,
                  // simple, safe defaults
                  style: {
                    "body": Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                      lineHeight: LineHeight.number(1.45),
                      fontSize: FontSize(16),
                    ),
                  },
                  onLinkTap: (url, _, _) async {
                    if (url == null) return;
                    // you can route or launch URL here
                  },
                )
              else
                SelectableText(
                  news.body,
                  style: const TextStyle(fontSize: 16, height: 1.45),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
