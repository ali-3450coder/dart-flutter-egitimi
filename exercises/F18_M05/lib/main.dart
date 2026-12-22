import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import 'catalog.dart';

const cacheKey = 'public-catalog:v1';

Future<String> fetchCatalog() async {
  final response = await web.window.fetch('/catalog.txt'.toJS).toDart;
  if (!response.ok) {
    throw StateError('HTTP ${response.status}');
  }
  final title = (await response.text().toDart).toDart.trim();
  if (title.isEmpty) {
    throw const FormatException('Boş katalog');
  }
  return title;
}

String? readCatalog() {
  try {
    return web.window.localStorage.getItem(cacheKey);
  } catch (_) {
    return null;
  }
}

void main() {
  runApp(
    MaterialApp(
      home: CatalogPage(
        catalog: Catalog(
          fetch: fetchCatalog,
          read: readCatalog,
          write: (value) => web.window.localStorage.setItem(cacheKey, value),
        ),
      ),
    ),
  );
}

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key, required this.catalog});

  final Catalog catalog;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String message = 'Henüz veri alınmadı';
  bool loading = false;

  Future<void> refresh() async {
    setState(() => loading = true);
    final result = await widget.catalog.load();
    if (!mounted) return;
    setState(() {
      message = result;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Web katalog laboratuvarı')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, semanticsLabel: message),
            ElevatedButton(
              onPressed: loading ? null : refresh,
              child: const Text('Veriyi yükle'),
            ),
          ],
        ),
      ),
    );
  }
}
