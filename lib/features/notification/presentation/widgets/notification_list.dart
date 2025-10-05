import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/notification_model.dart';
import '../../providers/notification_provider.dart';
import 'notification_item.dart';
import 'notification_skeleton.dart';

class NotificationList extends ConsumerWidget {
  const NotificationList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationListProvider);
    final notifier = ref.read(notificationListProvider.notifier);

    return state.when(
      loading: () => const NotificationSkeleton(),
      error: (e, _) =>
          _Error(message: e.toString(), onRetry: notifier.fetchInitial),
      data: (items) {
        if (items.isEmpty) return _Empty(onRefresh: notifier.fetchInitial);
        return _SectionedList(
          items: items,
          hasMore: notifier.hasMore,
          onLoadMore: notifier.fetchMore,
          onRefresh: notifier.fetchInitial,
        );
      },
    );
  }
}

class _SectionedList extends StatefulWidget {
  final List<NotificationModel> items;
  final bool hasMore;
  final Future<void> Function() onLoadMore; // <-- make this a Future
  final Future<void> Function() onRefresh;

  const _SectionedList({
    required this.items,
    required this.hasMore,
    required this.onLoadMore,
    required this.onRefresh,
  });

  @override
  State<_SectionedList> createState() => _SectionedListState();
}

class _SectionedListState extends State<_SectionedList> {
  final _controller = ScrollController();
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_maybeLoadMore);
  }

  void _maybeLoadMore() {
    if (!widget.hasMore || _loadingMore) return;
    if (!_controller.hasClients) return;

    // Use extentAfter for slivers
    const threshold = 200.0;
    final extentAfter = _controller.position.extentAfter;

    if (extentAfter < threshold) {
      _loadingMore = true;
      // Schedule after layout/semantics to avoid the assertion
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          await widget.onLoadMore(); // <-- await so the flag resets correctly
        } finally {
          if (mounted) _loadingMore = false;
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_maybeLoadMore);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sections = _groupByDay(widget.items);

    return RefreshIndicator.adaptive(
      onRefresh: widget.onRefresh,
      child: CustomScrollView(
        controller: _controller,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          for (final s in sections.entries) ...[
            SliverToBoxAdapter(child: _SectionHeader(title: s.key)),
            SliverList(
              delegate: SliverChildBuilderDelegate((context, i) {
                final n = s.value[i];
                NotificationType type;
                switch (n.type) {
                  case 'meet':
                    type = NotificationType.meet;
                    break;
                  case 'noticeBoard':
                    type = NotificationType.noticeBoard;
                    break;
                  case 'system':
                  default:
                    type = NotificationType.system;
                }
                return NotificationItem(
                  content: n.content,
                  createdDate: n.createdDate,
                  type: type,
                );
              }, childCount: s.value.length),
            ),
          ],
          if (widget.hasMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CupertinoActivityIndicator()),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
        ],
      ),
    );
  }

  Map<String, List<NotificationModel>> _groupByDay(
    List<NotificationModel> list,
  ) {
    final map = <String, List<NotificationModel>>{};
    for (final n in list) {
      final now = DateTime.now();
      final d = DateTime(
        n.createdDate.year,
        n.createdDate.month,
        n.createdDate.day,
      );
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));

      final key = d == today
          ? 'Hôm nay'
          : (d == yesterday ? 'Hôm qua' : '${d.day}/${d.month}/${d.year}');
      map.putIfAbsent(key, () => []).add(n);
    }
    return map;
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13.5,
          color: CupertinoColors.secondaryLabel,
          fontWeight: FontWeight.w600,
          letterSpacing: .2,
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final Future<void> Function() onRefresh;
  const _Empty({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              CupertinoIcons.bell_slash,
              size: 52,
              color: CupertinoColors.systemGrey,
            ),
            const SizedBox(height: 12),
            const Text('Chưa có thông báo', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 6),
            const Text(
              'Kéo xuống để làm mới',
              style: TextStyle(color: CupertinoColors.secondaryLabel),
            ),
            const SizedBox(height: 14),
            CupertinoButton.filled(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              onPressed: onRefresh,
              child: const Text('Làm mới'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Error extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _Error({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              CupertinoIcons.exclamationmark_triangle,
              size: 48,
              color: CupertinoColors.systemRed,
            ),
            const SizedBox(height: 12),
            const Text('Đã xảy ra lỗi'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: CupertinoColors.secondaryLabel,
                ),
              ),
            ),
            const SizedBox(height: 8),
            CupertinoButton(onPressed: onRetry, child: const Text('Thử lại')),
          ],
        ),
      ),
    );
  }
}
