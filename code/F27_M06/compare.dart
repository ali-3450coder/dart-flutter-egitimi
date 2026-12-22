import 'dart:io';

import 'reader.dart';

void main() {
  final body = File('fixture.json').readAsStringSync();
  print('Ham yanıt özel not içeriyor mu: ${body.contains('privateNote')}');

  final reading = readSnapshot(body, 'demo-a', {'b'}, 20);
  print('Reading: $reading');
  print('Reading özel not içeriyor mu: ${reading.toString().contains('privateNote')}');

  const errorBody =
      '{"jsonrpc":"2.0","id":1,"error":{"code":-1,"message":"dahili"}}';
  final errorReading = readSnapshot(errorBody, 'demo-a', {'b'}, 20);
  print('RPC hata durumu: ${errorReading.state}, blok: ${errorReading.block}');
}
