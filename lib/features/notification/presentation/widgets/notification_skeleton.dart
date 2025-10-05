import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class NotificationSkeleton extends StatelessWidget {
  const NotificationSkeleton({super.key, this.rows = 8});

  /// How many placeholder items to render.
  final int rows;

  Color _blockColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0x22FFFFFF) : const Color(0x15000000);
  }

  Widget _bar(BuildContext context, {double h = 14, double r = 8}) {
    return Container(
      height: h,
      decoration: BoxDecoration(
        color: _blockColor(context),
        borderRadius: BorderRadius.circular(r),
      ),
    );
  }

  Widget _item(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerColor, width: 0.4),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // leading icon square
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _blockColor(context),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(width: 12),
            // text lines + meta
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bar(context, h: 14, r: 6),
                  const SizedBox(height: 8),
                  _bar(context, h: 14, r: 6),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // type chip placeholder
                      Container(
                        height: 18,
                        width: 68,
                        decoration: BoxDecoration(
                          color: _blockColor(context),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // date line
                      Expanded(child: _bar(context, h: 12, r: 6)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // small top padding so the first card isn't glued to the header
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _item(context),
            childCount: rows,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }
}
