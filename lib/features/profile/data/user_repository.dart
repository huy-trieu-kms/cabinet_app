import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_path.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/services/dio_provider.dart';
import 'user_models.dart';

class UserRepository {
  UserRepository(this._ref);
  final Ref _ref;

  Future<UserInfo> getUserProfile() async {
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.get(ApiPath.userInfo);

      final data = response.data as Map<String, dynamic>;
      final result = data['resultObj'] as Map<String, dynamic>;

      return UserInfo.fromJson(result);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.response?.data['message'] ?? e.message;
      throw ApiException(msg, statusCode: code);
    }
  }
}
