import 'dart:convert';

typedef Portfolio = ({BigInt balance, String txId, BigInt amount});

Portfolio readPortfolio(String body, String expectedChain, int expectedId) {
  final Object? root = jsonDecode(body);
  if (root is! Map<String, dynamic> ||
      root['jsonrpc'] != '2.0' ||
      root['id'] is! int ||
      root['id'] != expectedId ||
      root.containsKey('error') == root.containsKey('result')) {
    throw const FormatException('RPC zarfı geçersiz.');
  }
  if (root.containsKey('error')) {
    final Object? error = root['error'];
    if (error is! Map<String, dynamic> ||
        error['code'] is! int ||
        error['message'] is! String) {
      throw const FormatException('RPC hata zarfı geçersiz.');
    }
    throw StateError('Düğüm okuma hatası: ${error['code']}');
  }
  final Object? result = root['result'];
  if (result is! Map<String, dynamic> || result['chain'] != expectedChain) {
    throw const FormatException('Ağ veya sonuç geçersiz.');
  }
  final Object? tx = result['tx'];
  if (tx is! Map<String, dynamic>) {
    throw const FormatException('İşlem alanı geçersiz.');
  }
  final Object? id = tx['id'];
  if (id is! String || id.trim().isEmpty) {
    throw const FormatException('İşlem kimliği geçersiz.');
  }
  return (
    balance: amount(result['balance']),
    txId: id,
    amount: amount(tx['amount']),
  );
}

BigInt amount(Object? value) {
  if (value is! String ||
      value.length > 40 ||
      !RegExp(r'^[0-9]+$').hasMatch(value)) {
    throw const FormatException('Ondalık miktar geçersiz.');
  }
  return BigInt.parse(value);
}
