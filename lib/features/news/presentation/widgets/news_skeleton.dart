import 'package:flutter/material.dart';

enum NewsSkeletonType { list, detail }

class NewsSkeleton extends StatelessWidget {
  final NewsSkeletonType type;
  const NewsSkeleton._(this.type, {super.key});

  const NewsSkeleton.list({Key? key}) : this._(NewsSkeletonType.list, key: key);
  const NewsSkeleton.detail({Key? key})
    : this._(NewsSkeletonType.detail, key: key);

  Widget _bar(BuildContext ctx, double w, {double h = 14}) {
    final c = Theme.of(ctx).colorScheme.primary.withAlpha(28);
    return Container(
      height: h,
      width: w,
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _card(BuildContext ctx) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [_bar(ctx, 240), _bar(ctx, 280), _bar(ctx, 160)],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case NewsSkeletonType.list:
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: 6,
          itemBuilder: (_, __) => _card(context),
        );

      case NewsSkeletonType.detail:
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bar(context, 260, h: 18),
                    _bar(context, 200),
                    const SizedBox(height: 8),
                    _bar(context, 320),
                    _bar(context, 300),
                    _bar(context, 280),
                    _bar(context, 240),
                  ],
                ),
              ),
            ),
          ],
        );
    }
  }
}
