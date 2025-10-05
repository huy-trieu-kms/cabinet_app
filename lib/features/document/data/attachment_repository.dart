import 'dart:io';

import 'package:cabinet_app/core/models/api_response.dart';
import 'package:cabinet_app/features/document/data/attachment_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/api_path.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/services/dio_provider.dart';

class AttachmentRepository {
  final Ref _ref;
  AttachmentRepository(this._ref);

  Future<ApiResponse<List<Attachment>>> getAttachmentByMeeting(
    String meetingId,
  ) async {
    final dio = _ref.read(dioProvider);
    try {
      final resp = await dio.get(ApiPath.getMeetingAttachments(meetingId));
      final data = resp.data as Map<String, dynamic>;
      return ApiResponse.fromJson(
        data,
        (json) =>
            (json as List<dynamic>).map((e) => Attachment.fromJson(e)).toList(),
      );
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg =
          (e.response?.data is Map && e.response?.data['message'] != null)
          ? e.response?.data['message']
          : e.message;
      throw ApiException(msg, statusCode: code);
    }
  }

  /// Downloads bytes and returns the absolute local file path (with extension).
  Future<String> downloadAttachment(String path) async {
    final dio = _ref.read(dioProvider);

    try {
      final resp = await dio.get<List<int>>(
        ApiPath.downloadAttachment(path), // make sure this URL-encodes path
        options: Options(responseType: ResponseType.bytes),
      );

      // Try to get filename from Content-Disposition; fall back to last segment
      String fileName =
          _filenameFromHeader(resp.headers.value('content-disposition')) ??
          Uri.decodeComponent(path.split('/').last);

      // Save into cache so iOS QuickLook can read it
      final dir = await getTemporaryDirectory();
      final savePath = '${dir.path}/$fileName';

      final file = File(savePath);
      await file.writeAsBytes(resp.data!, flush: true);

      return savePath;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg =
          (e.response?.data is Map && e.response?.data['message'] != null)
          ? e.response?.data['message']
          : e.message;
      throw ApiException(msg, statusCode: code);
    }
  }

  String? _filenameFromHeader(String? cd) {
    if (cd == null) return null;
    // handles: attachment; filename=abc.pdf; filename*=UTF-8''abc.pdf
    final fnStar = RegExp(
      r"filename\*\s*=\s*UTF-8''([^;]+)",
      caseSensitive: false,
    ).firstMatch(cd)?.group(1);
    if (fnStar != null) return Uri.decodeFull(fnStar);

    final fn = RegExp(
      r'filename\s*=\s*"?([^";]+)"?',
      caseSensitive: false,
    ).firstMatch(cd)?.group(1);
    return fn;
  }
}

final attachmentRepositoryProvider = Provider<AttachmentRepository>(
  (ref) => AttachmentRepository(ref),
);
