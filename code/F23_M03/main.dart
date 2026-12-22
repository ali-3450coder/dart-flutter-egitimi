import 'dart:convert';

typedef Exchange = String Function(String request);

class TransportFailure implements Exception {}

class RpcFailure implements Exception {
  RpcFailure(this.code);
  final int code;
}

String readLabel(Exchange exchange) {
  final request = jsonEncode({
    'jsonrpc': '2.0',
    'method': 'demo_label',
    'id': 1,
  });
  final Object? decoded = jsonDecode(exchange(request));
  if (decoded is! Map<String, dynamic> ||
      decoded['jsonrpc'] != '2.0' ||
      decoded['id'] is! int ||
      decoded['id'] != 1) {
    throw const FormatException('Yanıt zarfı uyuşmadı.');
  }
  final hasResult = decoded.containsKey('result');
  final hasError = decoded.containsKey('error');
  if (hasResult == hasError) {
    throw const FormatException('Tek sonuç dalı gerekli.');
  }
  if (hasError) {
    final Object? error = decoded['error'];
    if (error is! Map<String, dynamic> ||
        error['code'] is! int ||
        error['message'] is! String) {
      throw const FormatException('RPC hata biçimi uyuşmadı.');
    }
    throw RpcFailure(error['code'] as int);
  }
  final Object? label = decoded['result'];
  if (label is! String) {
    throw const FormatException('Etiket metin olmalı.');
  }
  return label;
}

String fakeNode(String request) {
  final Object? decoded = jsonDecode(request);
  if (decoded is! Map<String, dynamic> ||
      decoded['jsonrpc'] != '2.0' ||
      decoded['method'] != 'demo_label' ||
      decoded['id'] is! int ||
      decoded['id'] != 1) {
    throw const FormatException('Yerel istek sözleşmesi uyuşmadı.');
  }
  return '{"jsonrpc":"2.0","id":1,"result":"yerel"}';
}

void main() {
  print('Düğüm etiketi: ${readLabel(fakeNode)}');
}
