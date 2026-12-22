import 'main.dart';

String classification(Exchange exchange) {
  try {
    return readLabel(exchange);
  } on TransportFailure {
    return 'taşıma';
  } on FormatException {
    return 'biçim';
  } on RpcFailure catch (error) {
    return 'RPC ${error.code}';
  }
}

void main() {
  if (classification(fakeNode) != 'yerel' ||
      classification((_) => throw TransportFailure()) != 'taşıma' ||
      classification((_) => '{') != 'biçim' ||
      classification((_) => '{"jsonrpc":"2.0","id":2,"result":"x"}') !=
          'biçim' ||
      classification((_) => '{"jsonrpc":"2.0","id":1,"result":3}') != 'biçim' ||
      classification(
            (_) => '{"jsonrpc":"2.0","id":1,"result":"x","error":{}}',
          ) !=
          'biçim' ||
      classification((_) => '{"jsonrpc":"2.0","id":1,"error":{"code":-1}}') !=
          'biçim' ||
      classification(
            (_) => '{"jsonrpc":"2.0","id":1,"error":{"code":-32601,"message":"Yerel hata"}}',
          ) !=
          'RPC -32601') {
    throw StateError('Hata sınıflandırması uyuşmadı.');
  }
  print('Taşıma, biçim ve RPC hata ayrımı doğrulandı.');
}
