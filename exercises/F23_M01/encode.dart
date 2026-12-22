import 'dart:convert';

String encodeText(String text) {
  return base64Encode(text.codeUnits);
}
