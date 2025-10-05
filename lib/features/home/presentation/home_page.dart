import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cabinet_app/core/services/sse_service.dart';
import '../../auth/providers/auth_provider.dart';
import 'widgets/home_calendar.dart';
import 'widgets/home_schedule.dart';
import 'widgets/home_schedule_skeleton.dart';
import '../../profile/providers/profile_provider.dart';
import '../providers/home_provider.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  DateTime _selectedDay = DateTime.now();
  bool _kickedOff = false;

  // Track pull-to-refresh so we can hide the calendar’s overlay spinner.
  bool _pulling = false;

  void _kickoffParallelFetches() {
    if (_kickedOff) return;
    _kickedOff = true;

    final meetingsState = ref.read(homeProvider).meetings;
    final alreadyLoaded =
        meetingsState.hasValue &&
        !(meetingsState.isLoading || meetingsState.isRefreshing);

    if (!alreadyLoaded) {
      ref.read(homeProvider.notifier).fetchMeetings();
    }
    ref.read(profileProvider.notifier).loadProfile(force: false);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = ref.read(authControllerProvider);
      if (auth.isAuthenticated) _kickoffParallelFetches();
    });
  }

  Future<void> _refresh() async {
    setState(() => _pulling = true);
    try {
      await ref.read(homeProvider.notifier).refresh();
      await ref.read(profileProvider.notifier).loadProfile(force: true);
    } finally {
      if (mounted) setState(() => _pulling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kick off fetches when auth flips to authenticated.
    ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (next.isAuthenticated) _kickoffParallelFetches();
    });

    // Keep SSE alive after login
    ref.watch(sseServiceProvider);

    final meetingsAsync = ref.watch(homeProvider).meetings;
    final isInitialLoading = meetingsAsync.isLoading && !_pulling;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Calendar (always visible)
              SliverToBoxAdapter(
                child: HomeCalendar(
                  onDaySelected: (day) => setState(() => _selectedDay = day),
                  meetings: meetingsAsync.asData?.value ?? const [],
                  // Show overlay spinner only on initial load, not during pull
                  isLoading: isInitialLoading,
                ),
              ),

              // Content (no nested ListView anywhere)
              ...meetingsAsync.when<List<Widget>>(
                loading: () => const [
                  HomeScheduleSkeletonSliver(rows: 5),
                  SliverToBoxAdapter(child: SizedBox(height: 8)),
                ],
                error: (err, _) => [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text('Lỗi: $err')),
                    ),
                  ),
                ],
                data: (list) => [
                  if (list.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: Text('Không có cuộc họp')),
                      ),
                    )
                  else
                    SliverToBoxAdapter(
                      child: HomeSchedule(
                        meetings: list,
                        selectedDay: _selectedDay,
                        embedded: true, // parent scrolls; no nested ListView
                      ),
                    ),
                ],
              ),

              // Ensure there’s always some space so pull-to-refresh feels natural
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              // If the whole content is shorter than viewport, allow stretching:
              const SliverFillRemaining(
                hasScrollBody: false,
                child: SizedBox(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
