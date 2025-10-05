import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/constants/router.dart';
import '../core/constants/string.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/change-password/presentation/get_otp_change_password_page.dart';
import '../features/document/presentation/document_page.dart';
import '../features/news/presentation/news_detai_page.dart';
import '../features/news/presentation/news_page.dart';
import '../features/register/presentation/register_page.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/home/presentation/home_page.dart';
import '../features/meetings/presentation/meeting_page.dart';
import '../features/notification/presentation/notification_page.dart';
import '../features/meetings/presentation/meeting_detail_page.dart';
import '../features/forgot-password/presentation/forgot_password_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../widgets/app_scaffold.dart';
import 'router_notifier.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);

  return GoRouter(
    initialLocation: RouteString.login,
    debugLogDiagnostics: true,
    refreshListenable: notifier,
    routes: [
      GoRoute(
        path: RouteString.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RouteString.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: RouteString.getOtpChangePassword,
        builder: (context, state) => const GetOtpChangePasswordPage(),
      ),
      GoRoute(
        path: RouteString.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: RouteString.notifications,
        name: AppStrings.notificationsTitle,
        builder: (context, state) => const NotificationPage(),
      ),
      GoRoute(
        path: RouteString.documents,
        name: AppStrings.documentsTitle,
        builder: (context, state) => const DocumentPage(),
      ),
      GoRoute(
        path: '/news/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return NewsDetailPage(newsId: id);
        },
      ),
      GoRoute(
        path: '/meetings/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return MeetingDetailPage(meetingId: id);
        },
      ),
      ShellRoute(
        builder: (context, state, child) {
          final title = state.topRoute?.name ?? "App";
          return AppScaffold(title: title, child: child);
        },
        routes: [
          GoRoute(
            path: RouteString.home,
            name: AppStrings.homeTitle, // Make sure this is set
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomePage()),
          ),
          GoRoute(
            path: RouteString.meetings,
            name: AppStrings.meetingsTitle,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: MeetingPage()),
          ),
          GoRoute(
            path: RouteString.profile,
            name: AppStrings.profileTitle,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfilePage()),
          ),
          GoRoute(
            path: RouteString.news,
            name: AppStrings.newsTitle,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: NewsPage()),
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final isLoggedIn = authState.token != null && authState.token!.isNotEmpty;
      final isFirstLogin = authState.isFirstLogin;

      final loggingIn = state.matchedLocation == RouteString.login;
      final resetting = state.matchedLocation == RouteString.forgotPassword;
      final registering = state.matchedLocation == RouteString.register;
      final changingPwd =
          state.matchedLocation == RouteString.getOtpChangePassword;

      if (!isLoggedIn) {
        if (loggingIn || resetting || registering || changingPwd) {
          return null;
        }
        return RouteString.login;
      }

      if (isFirstLogin && !changingPwd) {
        return null;
      }

      return null;
    },
  );
});
