import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Girilen metni UTF-8 baytlarına çevirir ve `package:crypto` ile gerçek
/// SHA-256 özetini hesaplayıp onaltılık (hex) metin olarak döndürür.
///
/// Bu işlev [hash_demo.py](../hash_demo.py) dosyasındaki Python
/// `hashlib.sha256(message).hexdigest()` çağrısının Dart karşılığıdır;
/// aynı girdi baytları için aynı hex digest üretir.
String sha256Hex(String input) {
  final bytes = utf8.encode(input);
  final digest = sha256.convert(bytes);
  return digest.toString();
}
