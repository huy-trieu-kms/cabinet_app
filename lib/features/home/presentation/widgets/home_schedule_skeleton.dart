import 'package:flutter/material.dart';

class HomeScheduleSkeletonSliver extends StatelessWidget {
  const HomeScheduleSkeletonSliver({super.key, this.rows = 5});
  final int rows;

  Color _block(BuildContext c) => Theme.of(c).brightness == Brightness.dark
      ? const Color(0x22FFFFFF)
      : const Color(0x15000000);

  Widget _card(BuildContext c) => Container(
    margin: const EdgeInsets.symmetric(vertical: 8),
    padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
    decoration: BoxDecoration(
      color: Theme.of(c).cardColor,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x11000000),
          blurRadius: 12,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // title
        Container(
          height: 16,
          decoration: BoxDecoration(
            color: _block(c),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 10),
        // where/format
        Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: _block(c),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 12,
                decoration: BoxDecoration(
                  color: _block(c),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // agenda lines
        Container(
          height: 12,
          decoration: BoxDecoration(
            color: _block(c),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 12,
          decoration: BoxDecoration(
            color: _block(c),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 10),
        // buttons row
        Row(
          children: [
            Container(
              height: 34,
              width: 110,
              decoration: BoxDecoration(
                color: _block(c),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 34,
              width: 120,
              decoration: BoxDecoration(
                color: _block(c),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _row(BuildContext c, bool isLast) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // timeline
          Column(
            children: [
              Container(
                width: 34,
                height: 12,
                decoration: BoxDecoration(
                  color: _block(c),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  width: 2,
                  height: 56,
                  color: Colors.grey.shade300,
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(child: _card(c)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (c, i) => _row(c, i == rows - 1),
        childCount: rows,
      ),
    );
  }
}
