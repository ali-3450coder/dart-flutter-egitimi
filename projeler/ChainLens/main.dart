import 'dart:convert';
import 'dart:io';

import 'reader.dart';

const cases = ['fresh', 'stale', 'reorg', 'wrong-chain', 'rpc-error'];

String page(String scenario, String body) {
  final now = scenario == 'stale' ? 21 : 20;
  final active = scenario == 'reorg' ? {'c'} : {'b'};
  const expected = 'demo-a';
  final reading = readSnapshot(body, expected, active, now);
  final details = switch (reading.state) {
    'fresh' || 'stale' => _details(reading, body, now),
    'wrong-chain' => '<p role="status">Ağ uyuşmuyor.</p>',
    'orphaned' => '<p role="status">Blok etkin zincirden çıktı.</p>',
    _ => '<p role="status">RPC yanıtı alınamadı.</p>',
  };
  final links = cases
      .map((item) {
        final current = item == scenario ? ' aria-current="page"' : '';
        return '<a href="/?case=$item"$current>$item</a>';
      })
      .join(' ');
  return '''
<!doctype html>
<html lang="tr">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>ChainLens</title>
<style>
body {max-width: 45rem; margin: 3rem auto; padding: 0 1rem; font: 1rem/1.55 system-ui; color: #13223a; background: #f5f7fb}
nav {display: flex; gap: .8rem; flex-wrap: wrap; margin-bottom: 2rem}
a {color: #1c4988} a[aria-current] {font-weight: bold}
main {background: white; border: 1px solid #d9e0ea; border-radius: .6rem; padding: 1.5rem}
dd {overflow-wrap: anywhere}
</style>
<h1>ChainLens</h1>
<nav aria-label="Deney senaryoları">$links</nav>
<main>
<h2>Salt okunur zincir görünümü</h2>
<p>Beklenen ağ <strong>$expected</strong></p>
<p>Kaynak <strong>Yerel F27_M06 sentetik JSON-RPC</strong></p>
$details
</main>
</html>
''';
}

String _details(Reading reading, String body, int now) {
  final record =
      (jsonDecode(body) as Map<String, dynamic>)['result']
          as Map<String, dynamic>;
  final age = now - (record['time'] as int);
  final label = reading.state == 'stale' ? 'Gecikmiş veri' : 'Güncel veri';
  const escape = HtmlEscape();
  return '''
<p role="status">$label</p>
<dl>
<dt>Gözlem yaşı</dt><dd>$age sentetik saniye</dd>
<dt>Blok</dt><dd>${escape.convert(reading.block!)}</dd>
<dt>Bakiye</dt><dd>${reading.balance}</dd>
<dt>İşlem</dt><dd>${escape.convert(reading.tx!)}</dd>
</dl>
''';
}

Future<HttpServer> startServer({int port = 0}) async {
  final path = Platform.script.resolve('fixture.json');
  final original = await File.fromUri(path).readAsString();
  final edited = jsonDecode(original) as Map<String, dynamic>;
  (edited['result'] as Map<String, dynamic>)['chain'] = 'demo-b';
  final wrongChain = jsonEncode(edited);
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  server.listen((request) async {
    final response = request.response;
    final scenario = request.uri.queryParameters['case'] ?? 'fresh';
    if (request.method != 'GET' ||
        request.uri.path != '/' ||
        !cases.contains(scenario)) {
      response.statusCode = HttpStatus.notFound;
      await response.close();
      return;
    }
    final body = switch (scenario) {
      'wrong-chain' => wrongChain,
      'rpc-error' => '{"jsonrpc":"2.0","id":1,"error":{"code":-32000}}',
      _ => original,
    };
    response.headers.contentType = ContentType.html;
    response.write(page(scenario, body));
    await response.close();
  });
  return server;
}

Future<void> main() async {
  final server = await startServer(port: 8080);
  stdout.writeln('ChainLens http://127.0.0.1:${server.port}');
}
