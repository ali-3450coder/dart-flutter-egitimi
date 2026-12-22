import 'dart:convert';
import 'dart:io';

import 'main.dart';

Future<void> main() async {
  final server = await startServer();
  final client = HttpClient();
  try {
    for (final scenario in cases) {
      final response = await (await client.getUrl(
        Uri.http('127.0.0.1:${server.port}', '/', {'case': scenario}),
      )).close();
      final body = await utf8.decoder.bind(response).join();
      final accepted = scenario == 'fresh' || scenario == 'stale';
      final label = switch (scenario) {
        'fresh' => 'Güncel veri',
        'stale' => 'Gecikmiş veri',
        'wrong-chain' => 'Ağ uyuşmuyor.',
        'reorg' => 'Blok etkin zincirden çıktı.',
        _ => 'RPC yanıtı alınamadı.',
      };
      if (response.statusCode != 200 ||
          !body.contains(label) ||
          !body.contains('demo-a') ||
          !body.contains('sentetik JSON-RPC') ||
          body.contains('9007199254740993') != accepted ||
          body.contains('yerel-1') != accepted ||
          body.contains('Gözlem yaşı') != accepted ||
          body.contains('sentetik-ic') ||
          (accepted &&
              !body.contains(
                scenario == 'fresh'
                    ? '10 sentetik saniye'
                    : '11 sentetik saniye',
              ))) {
        throw StateError('Beklenmeyen görünüm: $scenario');
      }
    }
    final response = await (await client.postUrl(
      Uri.http('127.0.0.1:${server.port}'),
    )).close();
    await response.drain();
    if (response.statusCode != 404) throw StateError('POST kabul edildi.');
    stdout.writeln('5 görünüm ve POST reddi doğrulandı.');
  } finally {
    client.close(force: true);
    await server.close(force: true);
  }
}
