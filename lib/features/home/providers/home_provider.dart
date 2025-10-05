import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../meetings/data/meeting_models.dart';
import '../../meetings/providers/metting_provider.dart';

class HomeState {
  final AsyncValue<List<Meeting>> meetings;
  const HomeState({required this.meetings});
}

class HomeNotifier extends Notifier<HomeState> {
  bool _isFetching = false;

  @override
  HomeState build() {
    // Do NOT fetch here. Wait until HomePage triggers it.
    return const HomeState(meetings: AsyncValue.loading());
  }

  Future<void> _fetchMeetings() async {
    try {
      final repo = ref.read(meetingRepositoryProvider);
      final meetings = await repo.fetchMeetings();
      state = HomeState(meetings: AsyncValue.data(meetings));
    } catch (e, st) {
      state = HomeState(meetings: AsyncValue.error(e, st));
    } finally {
      _isFetching = false;
    }
  }

  Future<void> fetchMeetings() async {
    if (_isFetching) return;
    _isFetching = true;
    state = const HomeState(meetings: AsyncValue.loading());
    await _fetchMeetings();
  }

  Future<void> refresh() => fetchMeetings();
}

final homeProvider = NotifierProvider<HomeNotifier, HomeState>(
  HomeNotifier.new,
);
