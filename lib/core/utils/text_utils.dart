import 'package:html_unescape/html_unescape.dart';

final _tagRegex = RegExp(r'<[^>]+>', multiLine: true, caseSensitive: false);
final _wsRegex = RegExp(r'\s+', multiLine: true);

bool looksLikeHtml(String s) =>
    s.isNotEmpty && (_tagRegex.hasMatch(s) || s.contains('&'));

String htmlToSnippet(String html, {int maxChars = 140}) {
  var text = html.replaceAll(_tagRegex, ' ');
  text = HtmlUnescape().convert(text); // <-- now resolves
  text = text.replaceAll(_wsRegex, ' ').trim();
  if (text.length > maxChars) text = '${text.substring(0, maxChars).trim()}…';
  return text;
}
