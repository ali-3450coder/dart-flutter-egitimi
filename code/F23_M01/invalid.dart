import 'dart:convert';

void main() {
  try {
    base64Decode('*');
  } on FormatException {
    print('Base64 biçimi geçersiz.');
    return;
  }
  throw StateError('Geçersiz veri kabul edildi.');
}
