import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel_desk_demo/client.dart';

void main() {
  test('Entegrasyon: yetki, geçici hata, kaynak ve maskeleme', () async {
    final port = Platform.environment['SENTINEL_PORT'];
    if (port == null) {
      fail(
        'Bu test çıplak `flutter test` ile çalışmaz; gerçek backend\'i '
        'başlatıp SENTINEL_PORT ortam değişkenini veren sarmalayıcıyı '
        'kullan: code/F26_M07 dizininde python -X utf8 -B flutter_check.py test',
      );
    }
    final uri = Uri.http('127.0.0.1:$port', '/events');
    expect(await SentinelClient(uri, 'denied').read(), isNull);
    final view = await SentinelClient(uri, 'demo').read();
    expect(view?.title, 'Bakım olayı görüntülendi.');
    expect(view?.sources, ['a']);
    final client = HttpClient();
    try {
      final request = await client.getUrl(uri);
      request.headers.set('x-demo-session', 'demo');
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      expect(response.statusCode, 200);
      expect(jsonDecode(body), {
        'title': 'Bakım olayı görüntülendi.',
        'events': ['a', 'b'],
        'sources': ['a'],
      });
    } finally {
      client.close(force: true);
    }
  });
}
