import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_path.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/services/dio_provider.dart';
import 'news_models.dart';

class NewsRepository {
  NewsRepository(this._ref);
  final Ref _ref;

  Future<NewsResponse> getNews({int top = 50, int skip = 0}) async {
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.get(
        '${ApiPath.getNews}?\$top=$top&\$skip=$skip',
      );
      final data = response.data as Map<String, dynamic>;
      return NewsResponse.fromJson(data);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.response?.data['message'] ?? e.message;
      throw ApiException(msg, statusCode: code);
    }
  }

  Future<News> getNewsDetail(String id) async {
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.get(ApiPath.getNewsDetail(id));
      final data = response.data as Map<String, dynamic>;
      return News.fromJson(data);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.response?.data['message'] ?? e.message;
      throw ApiException(msg, statusCode: code);
    }
  }
}
