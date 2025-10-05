import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_badge.dart';

class AppBottomNavItem {
  final IconData icon;
  final String title;
  final double size;

  /// Optional small count badge (e.g., unread = 3). If null/0 -> hidden.
  final int? badgeCount;

  /// If true and badgeCount is null, show a small dot.
  final bool showDot;

  const AppBottomNavItem({
    required this.icon,
    required this.title,
    this.size = 28,
    this.badgeCount,
    this.showDot = false,
  });
}

class AppBottomNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppBottomNavItem> items;

  final Color? backgroundColor;
  final Color? activeColor;
  final Color? inactiveColor;

  /// Spacing from the top edge of the bar to the items.
  final double contentTopPadding;

  /// Rounded radius for the bar’s top corners.
  final double topRadius;

  /// NEW: indicator thickness (height in px)
  final double indicatorHeight;

  /// NEW: indicator width in px (auto-centered under the active item)
  final double indicatorWidth;

  /// NEW: indicator border radius
  final double indicatorRadius;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor,
    this.activeColor,
    this.inactiveColor,
    this.contentTopPadding = 8.0,
    this.topRadius = 16.0,
    this.indicatorHeight = 6.0, // default thicker
    this.indicatorWidth = 56.0, // default wider
    this.indicatorRadius = 4.0, // default rounder
  });

  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}

class _AppBottomNavState extends State<AppBottomNav> {
  int? _pressedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final bg = widget.backgroundColor ?? Colors.white;
    final active = widget.activeColor ?? cs.primary;
    final inactive = widget.inactiveColor ?? Colors.grey;

    return PhysicalModel(
      color: bg,
      elevation: 8,
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(widget.topRadius),
        topRight: Radius.circular(widget.topRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final itemW = w / widget.items.length;

            // --- indicator geometry (centered pill) ---
            final indW = widget.indicatorWidth.clamp(12.0, itemW - 12.0);
            final indicatorLeft =
                itemW * widget.currentIndex + (itemW - indW) / 2;

            return SizedBox(
              height: 52,
              child: Stack(
                children: [
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: Container(
                      decoration: BoxDecoration(
                        color: bg,
                        border: Border(
                          top: BorderSide(color: cs.outlineVariant, width: 0.6),
                        ),
                      ),
                    ),
                  ),

                  // Items
                  Row(
                    children: List.generate(widget.items.length, (i) {
                      final item = widget.items[i];
                      final selected = i == widget.currentIndex;
                      final pressed = i == _pressedIndex;
                      final scale = pressed ? 0.92 : 1.0;

                      return SizedBox(
                        width: itemW,
                        child: InkWell(
                          onTap: () {
                            setState(() => _pressedIndex = null);
                            HapticFeedback.selectionClick();
                            widget.onTap(i);
                          },
                          onTapDown: (_) => setState(() => _pressedIndex = i),
                          onTapCancel: () =>
                              setState(() => _pressedIndex = null),
                          child: Padding(
                            padding: EdgeInsets.only(
                              top: widget.contentTopPadding,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedScale(
                                  scale: scale,
                                  duration: const Duration(milliseconds: 120),
                                  curve: Curves.easeOut,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Icon(
                                        item.icon,
                                        size: item.size,
                                        color: selected ? active : inactive,
                                      ),
                                      if ((item.badgeCount ?? 0) > 0)
                                        Positioned(
                                          right: -6,
                                          top: -2,
                                          child: AppBadge.count(
                                            item.badgeCount!,
                                          ),
                                        )
                                      else if (item.showDot)
                                        Positioned(
                                          right: -2,
                                          top: 2,
                                          child: AppBadge.dot(),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 180),
                                  curve: Curves.easeInOut,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: selected ? active : inactive,
                                  ),
                                  child: Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  // Centered TOP indicator (rounded pill)
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeInOut,
                    top: 0,
                    left: indicatorLeft,
                    child: Container(
                      width: indW,
                      height: widget.indicatorHeight,
                      decoration: BoxDecoration(
                        color: active,
                        borderRadius: BorderRadius.circular(
                          widget.indicatorRadius,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(
                              0x33000000,
                            ), // subtle glow (no withOpacity)
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Small badge widget (count or dot)
