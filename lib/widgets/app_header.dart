import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/constants/router.dart';
import 'app_badge.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  /// Optional: when > 0, show a numeric badge
  final int? notificationCount;

  /// Optional: when true (and notificationCount is null/0), show a small dot
  final bool showDot;

  /// Optional: override bell action (defaults to push notifications route)
  final VoidCallback? onBellTap;

  const AppHeader({
    super.key,
    required this.title,
    this.notificationCount,
    this.showDot = false,
    this.onBellTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasNumber = (notificationCount ?? 0) > 0;
    final shouldShowDot = !hasNumber && showDot;

    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      centerTitle: false,
      title: GestureDetector(
        onTap: () => context.go(RouteString.notifications),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      actions: [
        // Bell with badge
        Semantics(
          button: true,
          label: hasNumber
              ? 'Notifications, $notificationCount new'
              : 'Notifications',
          child: IconButton(
            onPressed:
                onBellTap ?? () => context.push(RouteString.notifications),
            splashRadius: 22,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(CupertinoIcons.bell, color: Colors.black87),
                if (hasNumber)
                  Positioned(
                    // tuck into top-right corner of the icon
                    right: -4,
                    top: -2,
                    child: AppBadge.count(notificationCount!),
                  )
                else if (shouldShowDot)
                  Positioned(right: 0, top: 2, child: AppBadge.dot()),
              ],
            ),
          ),
        ),
      ],
      iconTheme: const IconThemeData(color: Colors.black87),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}
