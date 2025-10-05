import 'package:cabinet_app/core/exceptions/api_exception.dart';
import 'package:cabinet_app/core/models/api_response.dart';
import 'package:cabinet_app/features/auth/data/auth_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_path.dart';
import '../../../core/services/dio_provider.dart';
import 'forgot_password_models.dart';

class ForgotPasswordRepository {
  ForgotPasswordRepository(this._ref);
  final Ref _ref;

  Future<ApiResponse> sendOtpRequest(GetOtpRequest req) async {
    final dio = _ref.read(dioProvider);
    try {
      final res = await dio.post(ApiPath.getOtpResetPwd, data: req.toJson());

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

  Future<ApiResponse<ResetPasswordResponse>> resetPassword(
    ResetPasswordRequest req,
  ) async {
    final dio = _ref.read(dioProvider);
    try {
      final res = await dio.post(ApiPath.resetPassword, data: req.toJson());

      return ApiResponse.fromJson(
        res.data as Map<String, dynamic>,
        (obj) => ResetPasswordResponse.fromJson(obj as Map<String, dynamic>),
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
