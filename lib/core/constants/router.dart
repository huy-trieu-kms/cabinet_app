class RouteString {
  static const String home = '/home';
  static const String meetings = '/meetings';
  static const String profile = '/profile';
  static const String notifications = '/notifications';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String documents = '/documents';
  static const String settings = '/settings';
  static const String register = '/register';
  static String documentDetailWithId(String id) => '/documents/$id';
  static String meetingDetailWithId(String id) => '/meetings/$id';
  static String getOtpChangePassword = '/get-otp-change-password';
  static String changePassword = '/change-password';
  static String meetingDetail(String id) => '/meetings/$id';
  static String newsDetail(String id) => '/news/$id';
  static const String news = '/news';
}
