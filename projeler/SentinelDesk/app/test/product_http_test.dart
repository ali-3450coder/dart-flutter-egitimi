import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel_summary/product_client.dart';

import 'product_support.dart';

void main() {
  test(
    'Persistent identities, scoped correlation, masking and rejected writes',
    () async {
      final h = ProductHarness();
      await h.open();
      try {
        final original = await h.request('GET', '/events', h.analyst);
        expect(original.status, 200);
        final events = decodeEvents(jsonDecode(original.body));
        expect(events.length, 3);
        expect(
          events
              .where((e) => e.group == 'api')
              .every((e) => e.related.length == 1),
          isTrue,
        );
        for (final secret in [
          'ogrenci@example.test',
          'DEMO_ONLY',
          'SYNTHETIC_ONLY',
          'LOCAL_FIXTURE',
        ]) {
          expect(original.body.contains(secret), isFalse);
        }
        expect((await h.request('GET', '/events', null)).status, 403);
        expect((await h.request('GET', '/events', '0' * 64)).status, 403);
        expect((await h.request('POST', '/import', h.viewer)).status, 403);
        expect((await h.request('GET', '/explanation', h.viewer)).status, 403);
        expect(
          (await h.request('POST', '/import', h.admin, body: '{')).status,
          400,
        );
        expect(
          (await h.request(
            'POST',
            '/import',
            h.admin,
            body: 'x' * 5000,
          )).status,
          413,
        );
        expect(
          (await h.request('GET', '/events', h.analyst)).body,
          original.body,
        );
        final other = await ProductClient(h.endpoint, h.other).load();
        expect(other.events.length, 1);
        final ownIds = events.map((e) => e.id).toSet();
        expect(other.events.any((e) => ownIds.contains(e.id)), isFalse);
        expect(other.sources.any(ownIds.contains), isFalse);
        await h.stop();
        await h.start();
        expect(
          (await h.request('GET', '/events', h.analyst)).body,
          original.body,
        );
        final revoke = await Process.start(h.python, [
          '-X',
          'utf8',
          '-B',
          '../product_store.py',
          h.database,
          'revoke',
        ]);
        revoke.stdout.drain<void>();
        revoke.stderr.drain<void>();
        revoke.stdin.write(h.analyst);
        await revoke.stdin.close();
        expect(await revoke.exitCode, 0);
        expect((await h.request('GET', '/events', h.analyst)).status, 403);
      } finally {
        await h.close();
      }
    },
  );

  test('Chunked body first byte rejects immediately and preserves SQLite', () async {
    final h = ProductHarness();
    await h.open();
    Socket? socket;
    try {
      final before = (await h.request('GET', '/events', h.analyst)).body;
      socket = await Socket.connect('127.0.0.1', h.endpoint.port);
      final response = socket.cast<List<int>>().transform(utf8.decoder).first;
      final watch = Stopwatch()..start();
      socket.write(
        'POST /import HTTP/1.1\r\nHost: 127.0.0.1\r\nAuthorization: Bearer ${h.admin}\r\nTransfer-Encoding: chunked\r\n\r\n1\r\nx\r\n',
      );
      await socket.flush();
      final body = await response.timeout(const Duration(seconds: 3));
      expect(body.startsWith('HTTP/1.1 400'), isTrue);
      expect(watch.elapsedMilliseconds, lessThan(2500));
      expect((await h.request('GET', '/events', h.analyst)).body, before);
    } finally {
      socket?.destroy();
      await h.close();
    }
  });

  test('Interrupted fake AI retries once; only complete source-checked answer publishes', () async {
    final h = ProductHarness();
    await h.open(fault: 'interrupt_once');
    try {
      final snapshot = await ProductClient(h.endpoint, h.analyst).load();
      expect(snapshot.title.startsWith('Yerel fake AI:'), isTrue);
      expect(
        snapshot.sources.every(snapshot.events.map((e) => e.id).contains),
        isTrue,
      );
      final health = jsonDecode(
        (await h.request('GET', '/health', h.analyst)).body,
      );
      expect(health, {'activeAi': 0, 'attempts': 2, 'completed': 1});
      expect(ProductClient.activeClients, 0);
    } finally {
      await h.close();
    }
  });

  for (final fault in [
    'interrupt_always',
    'foreign',
    'oversize',
    'frames',
    'slow',
  ]) {
    test(
      'Reject $fault, bound retry/deadline and close client resources',
      () async {
        final h = ProductHarness();
        await h.open(fault: fault);
        try {
          final watch = Stopwatch()..start();
          await expectLater(
            ProductClient(h.endpoint, h.analyst).load(),
            throwsA(anything),
          );
          expect(watch.elapsedMilliseconds, lessThan(6500));
          expect(ProductClient.activeClients, 0);
          final health = jsonDecode(
            (await h.request('GET', '/health', h.analyst)).body,
          ) as Map<String, dynamic>;
          expect(health['activeAi'], 0);
          expect(health['attempts'], fault == 'interrupt_always' ? 2 : 1);
          expect(health['completed'], 0);
        } finally {
          await h.close();
        }
      },
    );
  }

  test('Untrusted citation, duplicates and endpoint boundary are rejected', () async {
    final client = ProductClient(Uri.parse('http://127.0.0.1:8765'), '0' * 64);
    final id = 'evt_${'1' * 64}';
    for (final sources in [
      [id, id],
      ['evt_${'2' * 64}'],
      <String>[],
    ]) {
      expect(
        () => client.explanation(
          utf8.encode(
            '${jsonEncode({'type': 'complete', 'title': 'fake', 'sources': sources})}\n',
          ),
          {id},
        ),
        throwsA(isA<ProductFailure>()),
      );
    }
    for (final url in [
      'https://127.0.0.1:80',
      'http://example.test:80',
      'http://127.0.0.1:80/?secret=x',
    ]) {
      await expectLater(
        ProductClient(Uri.parse(url), '0' * 64).load(),
        throwsA(isA<ProductFailure>()),
      );
    }
    expect(ProductClient.activeClients, 0);
  });

  test('Measured authenticated persisted event reads', () async {
    final h = ProductHarness();
    await h.open();
    try {
      final samples = <int>[];
      for (var i = 0; i < 10; i++) {
        final watch = Stopwatch()..start();
        expect((await h.request('GET', '/events', h.analyst)).status, 200);
        samples.add(watch.elapsedMicroseconds);
      }
      samples.sort();
      // Ham ölçüm; donanıma göre başarı eşiği uydurulmaz.
      print(
        'P3_PERFORMANCE ${jsonEncode({'samples_us': samples, 'median_us': (samples[4] + samples[5]) ~/ 2, 'scope': 'Windows local Dart HTTP + Python SQLite; 3 visible synthetic events'})}',
      );
    } finally {
      await h.close();
    }
  });
}
