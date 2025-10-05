import 'package:cabinet_app/features/document/data/document_model.dart';

class ApiPath {
  static const login = 'admin/public/Authenticate/Login';
  static const register = 'admin/public/Authenticate/Register';
  static const userInfo = 'default/allow/UserInfo/UserInfo';
  static const isChangePasswordFirstLogin =
      'admin/allow/Accounts/CheckInitialPasswordChanged';
  static const changePassword = 'admin/public/Authenticate/UpdatePassword';
  static const getOtpChangePassword =
      'admin/public/Authenticate/GetOtpChangePass';
  static const resetPassword = 'admin/public/Authenticate/ResetPassword';
  static const getOtpResetPwd = 'admin/public/Authenticate/GetOtpForgotPass';
  static const getAvatar = 'admin/allow/Accounts/GetAvatar';
  static const uploadAvatar = 'admin/allow/Accounts/UploadAvatar';

  static String getDocuments(GetDocumentRequest req) {
    return 'admin/allow/Upload/ListFiles?tree=${req.tree ?? false}&${req.dir != null ? "dir=${req.dir}" : ""}';
  }

  static const uploadDocument = 'admin/allow/Upload/Upload';
  static String downloadDocument(String path) {
    return 'admin/allow/Upload/Download?path=$path';
  }

  static const getMeetings = 'buss/allow/LichHops';
  static String getDeputyByMeeting(String id) {
    return 'buss/allow/DaiBieus/GetDelegatesByMeeting?meetId=$id';
  }

  static String getMeetingAttachments(String id, {String? type = 'Meet'}) {
    return 'default/allow/Storage/GetAttachments?key=$id&type=$type';
  }

  static String downloadAttachment(String path) {
    return 'default/allow/Storage/Download/$path';
  }

  static String getDeputyDetail(String id) {
    return 'buss/allow/DaiBieus($id)';
  }

  static const getRoles = 'admin/allow/Roles';

  static const getNotification = 'default/auth/Notifies';
  static const sse = 'default/allow/Notification/Sse/sse';

  static const registerFirebaseToken = 'admin/allow/AccountDevices';

  static const getNews = '/buss/allow/BangTins';
  static String getNewsDetail(String id) {
    return '/buss/allow/BangTins($id)';
  }
}
