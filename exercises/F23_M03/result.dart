String resultText(Map<String, Object?> response, int expectedId) {
  if (response['jsonrpc'] != '2.0') {
    throw const FormatException('Sürüm uyuşmadı.');
  }
  final result = response['result'];
  if (result is! String) {
    throw const FormatException('Sonuç metin olmalı.');
  }
  return result;
}
