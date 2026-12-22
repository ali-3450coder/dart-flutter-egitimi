import 'dart:convert';

String encodeText(String text) {
  return base64Encode(utf8.encode(text));
}
