import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel_summary/summary.dart';

void main() {
  test(
    'Cumulative deadline expires while response keeps sending chunks',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      Timer? drip;
      try {
        server.listen((request) async {
          final response = request.response..bufferOutput = false;
          response.done.ignore();
          response.write('{');
          await response.flush();
          drip = Timer.periodic(const Duration(seconds: 1), (_) {
            response.write(' ');
          });
        });
        final uri = Uri.http(
          '127.0.0.1:${server.port}',
          '/summaries/${'0' * 64}',
        );
        await expectLater(fetchSummary(uri), throwsA(isA<TimeoutException>()));
      } finally {
        drip?.cancel();
        await server.close(force: true);
      }
    },
  );

  test('Read persisted SQLite row across Windows loopback', () async {
    final temp = await Directory.systemTemp.createTemp('sentinel_summary_');
    Process? server;
    try {
      final database = '${temp.path}/summary.sqlite';
      server = await Process.start(
        Platform.environment['PYTHON_BIN'] ?? 'python',
        ['-B', '../serve_summaries.py', database],
      );
      server.stderr.drain<void>();
      final address = await server.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .first
          .timeout(const Duration(seconds: 5));
      const expectedDigest =
          '744084398f35a85efb4e17193d980421ebcd0c89ee72fcab445e22b0ca945193';
      final endpoint = Uri.parse('$address/summaries/$expectedDigest');
      final probe = HttpClient();
      try {
        final request = await probe.getUrl(endpoint);
        request.headers.set('X-Demo-Role', 'reviewer');
        final response = await request.close();
        expect(response.statusCode, 503);
        expect(
          await response.transform(utf8.decoder).join(),
          '{"error":"STORAGE_UNAVAILABLE"}',
        );
      } finally {
        probe.close(force: true);
      }
      await expectLater(fetchSummary(endpoint), throwsFormatException);
      final importer = await Process.start(
        Platform.environment['PYTHON_BIN'] ?? 'python',
        ['-B', '../import_logscope.py', database],
      );
      final output = importer.stdout.transform(utf8.decoder).join();
      final error = importer.stderr.transform(utf8.decoder).join();
      importer.stdin.write(
        '{"accepted":2,"rejected":1,"matched":1,'
        '"levels":{"info":0,"warning":0,"error":1}}',
      );
      await importer.stdin.close();
      expect(await importer.exitCode, 0, reason: await error);
      final digest = (await output).trim();
      expect(digest, expectedDigest);
      final data = await fetchSummary(endpoint);
      expect(data.counts, {'accepted': 2, 'rejected': 1, 'matched': 1});
      expect(data.levels, {'info': 0, 'warning': 0, 'error': 1});
      await expectLater(
        fetchSummary(Uri.parse('$address/summaries/${'0' * 64}')),
        throwsFormatException,
      );
    } finally {
      if (server != null) {
        server.kill();
        await server.exitCode;
      }
      await temp.delete(recursive: true);
    }
  });
}
