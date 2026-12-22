import 'dart:convert';

typedef Reading = ({String state, String? block, BigInt? balance, String? tx});

Reading readSnapshot(
  String body,
  String expected,
  Set<String> active,
  int now,
) {
  Reading withheld(String state) =>
      (state: state, block: null, balance: null, tx: null);
  final Object? root = jsonDecode(body);
  if (root is! Map<String, dynamic> ||
      root['jsonrpc'] != '2.0' ||
      root['id'] is! int ||
      root['id'] != 1 ||
      root.containsKey('result') == root.containsKey('error')) {
    throw const FormatException('RPC zarfı geçersiz.');
  }
  if (root.containsKey('error')) return withheld('rpc-error');
  final Object? record = root['result'];
  if (record is! Map<String, dynamic>) {
    throw const FormatException('Sonuç nesnesi gerekli.');
  }
  if (record['chain'] != expected) return withheld('wrong-chain');
  final block = record['block'];
  final time = record['time'];
  final balance = record['balance'];
  final tx = record['tx'];
  if (block is! String ||
      block.trim().isEmpty ||
      time is! int ||
      time < 0 ||
      time > now ||
      balance is! String ||
      balance.length > 40 ||
      !RegExp(r'^[0-9]+$').hasMatch(balance) ||
      tx is! String ||
      tx.trim().isEmpty) {
    throw const FormatException('Sonuç alanları geçersiz.');
  }
  if (!active.contains(block)) return withheld('orphaned');
  return (
    state: now - time > 10 ? 'stale' : 'fresh',
    block: block,
    balance: BigInt.parse(balance),
    tx: tx,
  );
}
