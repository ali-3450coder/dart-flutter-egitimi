import 'package:flutter/material.dart';

import 'product_client.dart';

typedef ProductLoader = Future<ProductSnapshot> Function(
  Uri endpoint,
  String token,
);

class ProductApp extends StatefulWidget {
  const ProductApp({super.key, this.load});
  final ProductLoader? load;

  @override
  State<ProductApp> createState() => _ProductAppState();
}

class _ProductAppState extends State<ProductApp> {
  final endpoint = TextEditingController(text: 'http://127.0.0.1:8765');
  final token = TextEditingController();
  ProductSnapshot? data;
  bool busy = false;
  bool failed = false;
  int generation = 0;

  Future<void> read() async {
    final current = ++generation;
    setState(() {
      busy = true;
      failed = false;
      data = null;
    });
    try {
      final uri = Uri.parse(endpoint.text.trim());
      final value =
          await (widget.load ?? (uri, key) => ProductClient(uri, key).load())(
            uri,
            token.text.trim(),
          );
      if (mounted && current == generation)
        setState(() {
          data = value;
        });
    } catch (_) {
      if (mounted && current == generation)
        setState(() {
          failed = true;
        });
    } finally {
      if (mounted && current == generation)
        setState(() {
          busy = false;
        });
    }
  }

  void logout() {
    generation++;
    token.clear();
    setState(() {
      data = null;
      failed = false;
      busy = false;
    });
  }

  @override
  void dispose() {
    generation++;
    endpoint.dispose();
    token.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('Sentinel Desk — yerel olay inceleme')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Yalnız sentetik LogScope verisi · Yerel fake AI · Üretim kimlik servisi değildir.',
              ),
              TextField(
                controller: endpoint,
                enabled: !busy,
                decoration: const InputDecoration(
                  labelText: 'Yerel backend adresi',
                ),
              ),
              TextField(
                controller: token,
                enabled: !busy,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: 'Yerel erişim tokenı',
                ),
              ),
              Wrap(
                spacing: 12,
                children: [
                  FilledButton(
                    onPressed: busy ? null : read,
                    child: Text(failed ? 'Tekrar dene' : 'Olayları incele'),
                  ),
                  TextButton(
                    onPressed: logout,
                    child: const Text('Oturumu temizle'),
                  ),
                ],
              ),
              if (busy)
                const LinearProgressIndicator(
                  semanticsLabel: 'Olaylar yükleniyor',
                ),
              if (failed)
                const Text('Olaylar veya tamamlanmış açıklama alınamadı.'),
              if (data case final value?) ...[
                Semantics(header: true, child: Text(value.title)),
                const Text(
                  'AI yalnız izinli kaynaklara dayalı sentetik bir yardımcıdır. Sonucu kendin değerlendir.',
                ),
                for (final event in value.events)
                  Card(
                    child: ListTile(
                      title: Text('${event.group} · ${event.level}'),
                      subtitle: SelectableText(
                        '${event.message}\nKaynak: ${event.source} · satır ${event.line}\nOlay: ${event.id}\nİlişkili: ${event.related.join(', ')}',
                      ),
                    ),
                  ),
                const Text('Doğrulanmış AI kaynak olayları'),
                for (final source in value.sources) SelectableText(source),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
