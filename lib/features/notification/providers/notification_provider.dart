import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/query_param.dart';
import '../data/notification_repository.dart';
import '../data/notification_model.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref);
});

final notificationListProvider =
    AsyncNotifierProvider<NotificationListNotifier, List<NotificationModel>>(
      NotificationListNotifier.new,
    );

class NotificationListNotifier extends AsyncNotifier<List<NotificationModel>> {
  static const int pageSize = 50;
  int _skip = 0;
  bool _hasMore = true;
  bool get hasMore => _hasMore;
  bool _isLoadingMore = false;
  List<NotificationModel> _items = [];

  @override
  Future<List<NotificationModel>> build() async {
    _skip = 0;
    _hasMore = true;
    _items = [];
    return await _fetch();
  }

  Future<void> fetchInitial() async {
    _skip = 0;
    _hasMore = true;
    _items = [];
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async => await _fetch());
  }

  Future<void> fetchMore() async {
    if (!_hasMore || _isLoadingMore) return;
    _isLoadingMore = true;
    try {
      await _fetch();
      state = AsyncData(List.from(_items));
    } catch (e, st) {
      state = AsyncError(e, st);
    }
    _isLoadingMore = false;
  }

  Future<List<NotificationModel>> _fetch() async {
    final repo = ref.read(notificationRepositoryProvider);
    final query = QueryParam($top: pageSize, $skip: _skip);
    final newItems = await repo.getNotifications(query);
    if (newItems.length < pageSize) {
      _hasMore = false;
    }
    _skip += newItems.length;
    _items.addAll(newItems);
    return List.from(_items);
  }

  Future<void> refresh() => fetchInitial();

  /// Push a new notification and deduplicate by id
  void pushNotification(NotificationModel newNoti) {
    final exists = _items.any((n) => n.id == newNoti.id);
    if (!exists) {
      _items.insert(0, newNoti); // Add to top
      state = AsyncData(List.from(_items));
    }
  }
}
