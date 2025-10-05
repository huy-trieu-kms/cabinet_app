import 'package:http_parser/http_parser.dart';

MediaType guessMediaType(String? ext) {
  switch ((ext ?? '').toLowerCase()) {
    case 'pdf':
      return MediaType('application', 'pdf');
    case 'png':
      return MediaType('image', 'png');
    case 'jpg':
    case 'jpeg':
      return MediaType('image', 'jpeg');
    case 'txt':
      return MediaType('text', 'plain');
    default:
      return MediaType('application', 'octet-stream');
  }
}
