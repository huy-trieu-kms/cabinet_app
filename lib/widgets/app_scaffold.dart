import 'package:cabinet_app/widgets/app_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import '../core/constants/router.dart';
import '../core/error/error_provider.dart';
import '../core/constants/string.dart';
import 'app_bottom_nav.dart';

final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

class AppScaffold extends ConsumerWidget {
  final Widget child;
  final String title;

  const AppScaffold({super.key, required this.child, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void onTap(int i) {
      ref.read(bottomNavIndexProvider.notifier).state = i;
      switch (i) {
        case 0:
          context.go(RouteString.home);
          break;
        case 1:
          context.go(RouteString.meetings);
          break;
        case 2:
          context.go(RouteString.news);
          break;
        case 3:
          context.go(RouteString.profile);
          break;
      }
    }

    // global error -> snackbar
    final error = ref.watch(errorProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (error != null && error.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
        ref.read(errorProvider.notifier).clearError();
      }
    });

    final items = const [
      AppBottomNavItem(icon: Icons.home, title: AppStrings.homeNav, size: 28),
      AppBottomNavItem(
        icon: Icons.video_call,
        title: AppStrings.meetingsNav,
        size: 28,
      ),
      AppBottomNavItem(
        icon: Icons.newspaper,
        title: AppStrings.newsNav,
        size: 28,
      ),
      AppBottomNavItem(
        icon: Icons.person,
        title: AppStrings.profileNav,
        size: 28,
      ),
    ];

    return Scaffold(
      appBar: AppHeader(title: title),
      backgroundColor: Colors.grey.shade200,
      body: child,
      bottomNavigationBar: AppBottomNav(
        currentIndex: ref.watch(bottomNavIndexProvider),
        onTap: onTap,
        items: items,
        backgroundColor: Colors.white,
        activeColor: Theme.of(context).colorScheme.primary,
        inactiveColor: Colors.grey,
        contentTopPadding: 8,
        topRadius: 16,

        indicatorHeight: 2,
        indicatorWidth: 120,
      ),
    );
  }
}
