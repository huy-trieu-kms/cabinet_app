import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_path.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/services/dio_provider.dart';
import 'meeting_models.dart';
import 'deputy_models.dart';

class MeetingRepository {
  MeetingRepository(this._ref);
  final Ref _ref;

  Future<List<Meeting>> fetchMeetings() async {
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.get(ApiPath.getMeetings);

      final data = response.data as Map<String, dynamic>;
      final result = data['value'] as List<dynamic>;

      return result.map((e) => Meeting.fromJson(e)).toList();
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.response?.data['message'] ?? e.message;
      throw ApiException(msg, statusCode: code);
    }
  }

  Future<MeetingDetailModel> fetchMeetingDetail(String id) async {
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.get('${ApiPath.getMeetings}($id)');
      final data = response.data as Map<String, dynamic>;
      return MeetingDetailModel.fromJson(data);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.response?.data['message'] ?? e.message;
      throw ApiException(msg, statusCode: code);
    }
  }

  Future<List<Deputy>> fetchDeputiesByMeeting(String id) async {
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.get(ApiPath.getDeputyByMeeting(id));
      final data = response.data as Map<String, dynamic>;
      final result = data['resultObj'] as List<dynamic>? ?? [];
      return result
          .map((e) => Deputy.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.response?.data['message'] ?? e.message;
      throw ApiException(msg, statusCode: code);
    }
  }

  Future<DeputyDetail> fetchDeputyDetail(String deputyId) async {
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.get(ApiPath.getDeputyDetail(deputyId));
      final data = response.data as Map<String, dynamic>;
      return DeputyDetail(
        odataContext: data['@odata.context'] as String? ?? '',
        userId: data['userId'] as String? ?? '',
        typeUser: data['typeUser'] as String? ?? '',
        email: data['email'] as String? ?? '',
        hoVaTen: data['hoVaTen'] as String? ?? '',
        phoneNumber: data['phoneNumber'] as String? ?? '',
        isQuanTriDonVi: data['isQuanTriDonVi'] as bool? ?? false,
        organizationId: data['organizationId'] as String? ?? '',
        id: data['id'] as String? ?? '',
        createdDate:
            DateTime.tryParse(data['createdDate'] ?? '') ?? DateTime.now(),
      );
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.response?.data['message'] ?? e.message;
      throw ApiException(msg, statusCode: code);
    }
  }
}
