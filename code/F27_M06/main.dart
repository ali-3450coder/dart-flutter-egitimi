import 'dart:io';

import 'reader.dart';

void main() {
  final body = File('fixture.json').readAsStringSync();
  final fresh = readSnapshot(body, 'demo-a', {'b'}, 20);
  final stale = readSnapshot(body, 'demo-a', {'b'}, 21);
  final orphaned = readSnapshot(body, 'demo-a', {'c'}, 21);
  print('${fresh.state} | ${fresh.block} | ${fresh.balance} | ${fresh.tx}');
  print('${stale.state} | ${stale.block}');
  print(orphaned.state);
}
