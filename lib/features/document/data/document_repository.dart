import 'package:cabinet_app/core/models/api_response.dart';
import 'package:cabinet_app/features/document/data/document_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_path.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/services/dio_provider.dart';

class DocumentRepository {
  DocumentRepository(this._ref);
  final Ref _ref;

  //TODO: refactor
  Future<List<Document>> fetchDocuments(GetDocumentRequest req) async {
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.get(ApiPath.getDocuments(req));

      final data = response.data as Map<String, dynamic>;
      final result = data['resultObj'] as List<dynamic>;

      return result.map((e) => Document.fromJson(e)).toList();
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.response?.data['message'] ?? e.message;
      throw ApiException(msg, statusCode: code);
    }
  }

  Future<ApiResponse<String>> uploadDocumentMultipart(
    UploadDocumentRequest req,
  ) async {
    final dio = _ref.read(dioProvider);
    final formData = await req.toFormData();

    try {
      final resp = await dio.post(
        ApiPath.uploadDocument,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      final data = resp.data as Map<String, dynamic>;
      return ApiResponse.fromJson(data, (json) => json as String);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg =
          (e.response?.data is Map && e.response?.data['message'] != null)
          ? e.response?.data['message']
          : e.message;
      throw ApiException(msg, statusCode: code);
    }
  }

  Future<ApiResponse<String>> downloadDocument(
    DowloadDocumentRequest request,
  ) async {
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.get(ApiPath.downloadDocument(request.path));

      final data = response.data as Map<String, dynamic>;

      return ApiResponse.fromJson(data, (json) => json as String);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.response?.data['message'] ?? e.message;
      throw ApiException(msg, statusCode: code);
    }
  }
}
