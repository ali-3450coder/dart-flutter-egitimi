import 'dart:convert';

void main() {
  final bytes = utf8.encode('çay');
  final encoded = base64Encode(bytes);
  print('Baytlar: ${bytes.join(', ')}');
  print('Base64: $encoded');
  print('Geri dönüş: ${utf8.decode(base64Decode(encoded))}');
}
