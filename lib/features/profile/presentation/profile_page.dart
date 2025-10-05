import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/string.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../utils/constants.dart';
import 'widgets/danger_zone.dart';
import 'widgets/header_card.dart';
import 'widgets/profile_skeleton.dart';
import 'widgets/section_card.dart';
import 'widgets/section_title.dart';
import 'widgets/setting_tile.dart';

List<String> mapRoles(dynamic roles) {
  if (roles == null) return const [];
  // Normalize to iterable of strings
  final Iterable<String> src = roles is String
      ? <String>[roles]
      : (roles as Iterable).map((e) => e.toString());

  // Map -> VN labels, dedupe, keep fallback
  return src
      .map((r) => userMapping[r.toLowerCase().trim()] ?? r)
      .toSet() // avoid duplicates
      .toList(growable: false);
}

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    Future<void> refresh() async {
      await ref.read(profileProvider.notifier).refresh();
    }

    return SafeArea(
      child: profile.when(
        data: (user) => RefreshIndicator(
          onRefresh: refresh,
          edgeOffset: 8,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HeaderCard(
                  name: user.displayName,
                  email: user.email,
                  roles: mapRoles(user.displayRole),
                  onCopyEmail: () async {
                    await Clipboard.setData(ClipboardData(text: user.email));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Copied email')),
                      );
                    }
                  },
                ),

                const SizedBox(height: 20),

                const SectionTitle(AppStrings.settingsTitle),
                const SizedBox(height: 8),
                SectionCard(
                  children: [
                    SettingTile(
                      icon: Icons.lock_person_rounded,
                      title: AppStrings.accountSettings,
                      onTap: () {
                        /* TODO */
                      },
                    ),
                    const ItemDivider(),
                    SettingTile(
                      icon: Icons.notifications_active_rounded,
                      title: AppStrings.notificationSettings,
                      onTap: () {
                        /* TODO */
                      },
                    ),
                    const ItemDivider(),
                    SettingTile(
                      icon: Icons.feedback_rounded,
                      title: AppStrings.feedback,
                      onTap: () {
                        /* TODO */
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const SectionTitle(AppStrings.otherTitle),
                const SizedBox(height: 8),
                SectionCard(
                  children: [
                    SettingTile(
                      icon: Icons.info_rounded,
                      title: AppStrings.aboutUs,
                      onTap: () {
                        /* TODO */
                      },
                    ),
                    const ItemDivider(),
                    SettingTile(
                      icon: Icons.help_center_rounded,
                      title: AppStrings.faq,
                      onTap: () {
                        /* TODO */
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                DangerZone(
                  onDelete: () {
                    /* TODO: confirm delete */
                  },
                  onLogout: () async {
                    await ref.read(authControllerProvider.notifier).logout();
                    if (context.mounted) context.go('/login');
                  },
                ),
              ],
            ),
          ),
        ),
        loading: () => const ProfileSkeleton(),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text('${AppStrings.errorPrefix}$e'),
          ),
        ),
      ),
    );
  }
}
