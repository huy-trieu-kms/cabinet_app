import 'package:cabinet_app/core/models/api_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_path.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/models/query_param.dart';
import '../../../core/services/dio_provider.dart';
import 'notification_model.dart';

class NotificationRepository {
  NotificationRepository(this._ref);
  final Ref _ref;

  Future<List<NotificationModel>> getNotifications(
    QueryParam queryParam,
  ) async {
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.get(
        ApiPath.getNotification,
        queryParameters: queryParam.toMap(),
      );

      final data = response.data as Map<String, dynamic>;
      final result = data['value'];
      if (result == null) {
        return <NotificationModel>[];
      }
      final list = result as List<dynamic>;
      final notifications = list
          .map((item) => NotificationModel.fromJson(item))
          .toList();
      notifications.sort((a, b) => b.createdDate.compareTo(a.createdDate));
      return notifications;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.response?.data['message'] ?? e.message;
      throw ApiException(msg, statusCode: code);
    }
  }

  Future<ApiResponse<dynamic>> registerFirebaseToken(
    RegisterFirebaseToken req,
  ) async {
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.post(
        ApiPath.registerFirebaseToken,
        data: req.toJson(),
      );
      return ApiResponse.fromJson(
        response.data as Map<String, dynamic>,
        (obj) => obj,
      );
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.response?.data['message'] ?? e.message;
      throw ApiException(msg, statusCode: code);
    }
  }
}
