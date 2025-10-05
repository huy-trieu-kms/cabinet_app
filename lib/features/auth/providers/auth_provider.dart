import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_provider.dart';
import '../../../core/logging/logging.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/storage/storage_service.dart';
import '../../../widgets/app_scaffold.dart';
import '../data/auth_models.dart';
import '../data/auth_repository.dart';

class AuthState {
  const AuthState({this.token, this.isFirstLogin = false});
  final String? token;
  final bool isFirstLogin;

  bool get isLoggedIn => token != null && token!.isNotEmpty;
  bool get isAuthenticated => isLoggedIn && !isFirstLogin;
}

final storageServiceProvider = Provider<StorageService>(
  (_) => StorageService(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref),
);

final authControllerProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    restore();
    return const AuthState();
  }

  Future<Map<String, dynamic>?> restoreSavedLogin(dynamic secureStorage) async {
    final savedEmail = await secureStorage.read(key: "saved_email");
    final savedPass = await secureStorage.read(key: "saved_password");
    if (savedEmail != null && savedPass != null) {
      return {'email': savedEmail, 'password': savedPass, 'rememberMe': true};
    }
    return null;
  }

  Future<void> restore() async {
    final storage = ref.read(storageServiceProvider);
    final token = await storage.readToken();
    if (token != null && token.isNotEmpty) {
      state = AuthState(token: token);
      ref.read(errorProvider.notifier).clearError();
    }
  }

  Future<(LoginResponse, bool)> login(String email, String password) async {
    final repo = ref.read(authRepositoryProvider);
    try {
      final response = await repo.login(email, password);
      final token = response.token;
      await ref.read(storageServiceProvider).saveToken(token);

      state = AuthState(token: token);

      try {
        await FirebaseService.registerAndSendFirebaseToken(ref);
      } catch (e) {
        logger.info('Failed to register Firebase token: $e');
      }

      final isFirstLogin = await isChangePasswordFirstLogin();
      state = AuthState(token: token, isFirstLogin: isFirstLogin);

      ref.read(errorProvider.notifier).clearError();
      return (response, isFirstLogin);
    } catch (e) {
      ref.read(errorProvider.notifier).setError(e.toString());
      rethrow;
    }
  }

  Future<(String?, bool)> loginWithRemember({
    required String email,
    required String password,
    required bool rememberMe,
    required dynamic secureStorage,
  }) async {
    try {
      final (response, needChangePwd) = await login(email, password);
      if (rememberMe) {
        await secureStorage.write(key: "saved_email", value: email);
        await secureStorage.write(key: "saved_password", value: password);
      } else {
        await secureStorage.delete(key: "saved_email");
        await secureStorage.delete(key: "saved_password");
      }
      return (null, needChangePwd);
    } catch (e) {
      logger.info(e);
      if (e is Exception && e.toString().contains('ApiException')) {
        return (e.toString(), false);
      }
      return ('Đã có lỗi xảy ra. Vui lòng thử lại.', false);
    }
  }

  Future<void> logout() async {
    await ref.read(storageServiceProvider).clearToken();
    ref.invalidate(bottomNavIndexProvider);
    state = const AuthState(token: null, isFirstLogin: false);
    ref.read(errorProvider.notifier).clearError();
  }

  Future<bool> isChangePasswordFirstLogin() async {
    final res = await ref.read(authRepositoryProvider).isFirstLogin();
    return !(res.resultObj ?? false); // Invert the result
  }
}
