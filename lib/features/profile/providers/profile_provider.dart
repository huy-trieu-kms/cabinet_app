import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/user_repository.dart';
import '../data/user_models.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(ref);
});

final profileProvider = NotifierProvider<ProfileNotifier, AsyncValue<UserInfo>>(
  ProfileNotifier.new,
);

class ProfileNotifier extends Notifier<AsyncValue<UserInfo>> {
  bool _hasLoaded = false;

  @override
  AsyncValue<UserInfo> build() {
    // start idle (or loading if you want a spinner somewhere)
    return const AsyncValue.loading();
  }

  Future<void> loadProfile({bool force = false}) async {
    if (_hasLoaded && !force) return;
    state = const AsyncLoading();
    try {
      final repo = ref.read(userRepositoryProvider);
      final user = await repo.getUserProfile();
      _hasLoaded = true;
      state = AsyncData(user);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> refresh() => loadProfile(force: true);
}
