import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/utils/mime_utils.dart';

Future<FormData?> pickFileAsFormData() async {
  final result = await FilePicker.platform.pickFiles(withData: true);
  if (result == null || result.files.isEmpty) return null;

  final file = result.files.single;
  final fileName = file.name;
  final mime = guessMediaType(file.extension); // fallback if null

  MultipartFile multipart;
  if (file.bytes != null) {
    // Web-safe / also works on mobile
    multipart = MultipartFile.fromBytes(
      file.bytes as Uint8List,
      filename: fileName,
      contentType: mime,
    );
  } else if (file.path != null) {
    // Mobile: stream from disk (more memory-friendly for large files)
    multipart = await MultipartFile.fromFile(
      file.path!,
      filename: fileName,
      contentType: mime,
    );
  } else {
    return null;
  }

  return FormData.fromMap({
    'file': multipart,
    'dir': '', // explicitly send empty dir as in your curl
  });
}
