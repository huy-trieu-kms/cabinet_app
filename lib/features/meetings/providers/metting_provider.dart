import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/meeting_repository.dart';
import '../data/meeting_models.dart';

final meetingRepositoryProvider = Provider<MeetingRepository>((ref) {
  return MeetingRepository(ref);
});

final meetingProvider =
    AsyncNotifierProvider.autoDispose<MeetingNotifier, List<Meeting>>(
      MeetingNotifier.new,
    );

final meetingDetailProvider = FutureProvider.autoDispose
    .family<MeetingDetailModel?, String>((ref, id) async {
      final link = ref.keepAlive(); // keep cache around
      final timer = Timer(const Duration(minutes: 2), link.close);
      ref.onDispose(timer.cancel);

      final repo = ref.read(meetingRepositoryProvider);
      return repo.fetchMeetingDetail(id);
    });

class MeetingNotifier extends AsyncNotifier<List<Meeting>> {
  static const int pageSize = 50;
  bool _hasMore = true;
  bool get hasMore => _hasMore;
  bool _isLoadingMore = false;
  List<Meeting> _items = [];

  @override
  Future<List<Meeting>> build() async {
    ref.keepAlive();
    return _items;
  }

  Future<void> fetchInitial() async {
    if (_items.isNotEmpty) {
      state = AsyncData(_items);
      return;
    }
    _hasMore = true;
    _items = [];
    state = const AsyncLoading();

    final repo = ref.read(meetingRepositoryProvider);
    final result = await AsyncValue.guard(() async => repo.fetchMeetings());

    final list = result.value ?? [];
    _hasMore = list.length >= pageSize;
    _items = List.from(list);
    state = AsyncData(_items);
  }

  Future<void> fetchMore() async {
    if (!_hasMore || _isLoadingMore) return;
    _isLoadingMore = true;
    try {
      final repo = ref.read(meetingRepositoryProvider);
      final newItems = await repo.fetchMeetings();
      if (newItems.length < pageSize) _hasMore = false;
      _items.addAll(newItems);
      state = AsyncData(List.from(_items));
    } catch (e, st) {
      state = AsyncError(e, st);
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> refresh() async {
    _hasMore = true;
    _items = [];
    state = const AsyncLoading();

    final repo = ref.read(meetingRepositoryProvider);
    final result = await AsyncValue.guard(() async => repo.fetchMeetings());

    final list = result.value ?? [];
    _hasMore = list.length >= pageSize;
    _items = List.from(list);
    state = AsyncData(_items);
  }
}
