import 'dart:convert';

typedef Exchange = String Function(String request);

String readEcho(Exchange exchange, String text) {
  final request = jsonEncode({
    'jsonrpc': '2.0',
    'method': 'demo_echo',
    'params': {'text': text},
    'id': 2,
  });
  final Object? decoded = jsonDecode(exchange(request));
  if (decoded is! Map<String, dynamic> ||
      decoded['jsonrpc'] != '2.0' ||
      decoded['id'] != 2) {
    throw const FormatException('Yanıt zarfı uyuşmadı.');
  }
  final Object? result = decoded['result'];
  if (result is! String) {
    throw const FormatException('Yankı sonucu metin olmalı.');
  }
  return result;
}

String fakeEchoNode(String request) {
  final Object? decoded = jsonDecode(request);
  if (decoded is! Map<String, dynamic> ||
      decoded['jsonrpc'] != '2.0' ||
      decoded['method'] != 'demo_echo' ||
      decoded['id'] != 2) {
    throw const FormatException('Yerel istek sözleşmesi uyuşmadı.');
  }
  final Object? params = decoded['params'];
  if (params is! Map<String, dynamic> || params['text'] is! String) {
    throw const FormatException('Parametre sözleşmesi uyuşmadı.');
  }
  final echoed = jsonEncode(params['text']);
  return '{"jsonrpc":"2.0","id":2,"result":$echoed}';
}

void main() {
  print('Yankı: ${readEcho(fakeEchoNode, 'merhaba')}');
}
