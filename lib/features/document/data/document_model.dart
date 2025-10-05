import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http_parser/http_parser.dart';
import '../../../core/utils/mime_utils.dart';

class Document {
  String fileName;
  String filePath;
  int fileSize;
  DateTime lastModified;
  bool isDirectory;
  String etag;
  DocumentTag tag;

  Document({
    required this.fileName,
    required this.filePath,
    required this.fileSize,
    required this.lastModified,
    required this.isDirectory,
    required this.etag,
    required this.tag,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      fileName: json['fileName'] ?? '',
      filePath: json['filePath'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      lastModified:
          DateTime.tryParse(json['lastModified'] ?? '') ?? DateTime.now(),
      isDirectory: json['isDirectory'] ?? false,
      etag: json['etag'] ?? '',
      tag: DocumentTag.fromJson(json['tag'] ?? json['tags'] ?? {}),
    );
  }
}

class DocumentTag {
  String originalName;
  String position;

  DocumentTag({required this.originalName, required this.position});

  factory DocumentTag.fromJson(Map<String, dynamic> json) {
    return DocumentTag(
      originalName: json['originalName'] ?? '',
      position: json['position'] ?? '',
    );
  }
}

class UploadDocumentRequest {
  final PlatformFile file; // from file_picker
  final String dir; // optional; you said to ignore, keep empty by default

  const UploadDocumentRequest({required this.file, this.dir = ''});

  Future<FormData> toFormData() async {
    final MediaType contentType = guessMediaType(file.extension);

    final MultipartFile part = file.bytes != null
        ? MultipartFile.fromBytes(
            file.bytes as Uint8List,
            filename: file.name,
            contentType: contentType,
          )
        : await MultipartFile.fromFile(
            file.path!,
            filename: file.name,
            contentType: contentType,
          );

    return FormData.fromMap({
      'file': part,
      'dir': dir, // can be ''
    });
  }
}

class GetDocumentRequest {
  String? dir;
  bool? tree = false;

  GetDocumentRequest({this.dir, this.tree});

  Map<String, dynamic> toJson() {
    return {'dir': dir, 'tree': tree};
  }
}

class DowloadDocumentRequest {
  String path;

  DowloadDocumentRequest({required this.path});

  Map<String, dynamic> toJson() {
    return {'path': path};
  }
}
