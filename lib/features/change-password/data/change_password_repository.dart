import 'package:cabinet_app/core/exceptions/api_exception.dart';
import 'package:cabinet_app/core/models/api_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_path.dart';
import '../../../core/services/dio_provider.dart';
import 'change_password_models.dart';

class ChangePasswordRepository {
  ChangePasswordRepository(this._ref);
  final Ref _ref;

  Future<ApiResponse> resetPassword(ForgotPasswordRequest req) async {
    final dio = _ref.read(dioProvider);
    try {
      final res = await dio.post(ApiPath.resetPassword, data: req.toJson());
      return ApiResponse.fromJson(
        res.data as Map<String, dynamic>,
        (obj) => obj,
      );
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      throw ApiException(
        e.response?.data['message']?.toString() ?? 'Unknown API error',
        statusCode: code,
      );
    }
  }

  Future<ApiResponse> getOtpResetPwd(String email) async {
    final dio = _ref.read(dioProvider);
    try {
      final res = await dio.post(
        ApiPath.getOtpResetPwd,
        data: {'email': email},
      );
      return ApiResponse.fromJson(
        res.data as Map<String, dynamic>,
        (obj) => obj,
      );
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      throw ApiException(
        e.response?.data['message']?.toString() ?? 'Unknown API error',
        statusCode: code,
      );
    }
  }
}
