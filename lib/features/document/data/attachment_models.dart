class Attachment {
  final String fileName;
  final String filePath;
  final int fileSize;
  final DateTime lastModified;
  final bool isDirectory;
  final String etag;
  final Map<String, dynamic> tags;

  Attachment({
    required this.fileName,
    required this.filePath,
    required this.fileSize,
    required this.lastModified,
    required this.isDirectory,
    required this.etag,
    required this.tags,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      fileName: json['fileName'] as String,
      filePath: json['filePath'] as String,
      fileSize: json['fileSize'] as int,
      lastModified: DateTime.parse(json['lastModified'] as String),
      isDirectory: json['isDirectory'] as bool,
      etag: json['etag'] as String,
      tags: Map<String, dynamic>.from(json['tags'] as Map),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileName': fileName,
      'filePath': filePath,
      'fileSize': fileSize,
      'lastModified': lastModified.toIso8601String(),
      'isDirectory': isDirectory,
      'etag': etag,
      'tags': tags,
    };
  }
}
