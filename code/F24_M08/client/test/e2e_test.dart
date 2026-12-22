import 'dart:io';

import 'package:f24_health_client/client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Gerçek yerel HTTP ve Flutter istemci durumu', () async {
    final port = Platform.environment['F24_HEALTH_PORT'];
    if (port == null) {
      fail(
        'Bu test çıplak `flutter test` ile çalışmaz; gerçek backend\'i '
        'başlatıp F24_HEALTH_PORT ortam değişkenini veren sarmalayıcıyı '
        'kullan: code/F24_M08 dizininde python -X utf8 -B flutter_check.py e2e',
      );
    }
    final uri = Uri.http('127.0.0.1:$port', '/health');
    final client = HealthClient();
    addTearDown(client.dispose);
    final observed = <String>[];
    client.addListener(() => observed.add(client.status));
    await client.check(uri, 'demo-1');
    await client.check(uri, 'Invalid');
    expect(observed, ['ready', 'rejected']);
  });
}
