import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'catalog_model.dart';
import 'catalog_repository.dart';

void main() {
  final demo = ManualCatalogRepository();
  runApp(AsyncCatalogApp(repository: demo, completeDemo: demo.complete));
}

class AsyncCatalogApp extends StatelessWidget {
  const AsyncCatalogApp({
    super.key,
    required this.repository,
    required this.completeDemo,
  });

  final CatalogRepository repository;
  final VoidCallback completeDemo;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CatalogModel>(
      create: (_) => CatalogModel(repository),
      child: MaterialApp(home: CatalogPage(completeDemo: completeDemo)),
    );
  }
}

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key, required this.completeDemo});
  final VoidCallback completeDemo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Asenkron katalog')),
      body: Consumer<CatalogModel>(
        builder: (context, model, child) {
          final loading = model.status == CatalogStatus.loading;
          final message = switch (model.status) {
            CatalogStatus.initial => 'Henüz istek yok',
            CatalogStatus.loading => 'Yükleniyor…',
            CatalogStatus.empty => 'Kayıt yok',
            CatalogStatus.error => model.errorMessage,
            CatalogStatus.success => 'Ürünler: ${model.names.join(', ')}',
          };
          return Column(
            children: [
              Text(message),
              TextButton(
                onPressed: loading ? null : () => model.load(DemoScenario.data),
                child: const Text('Örnek veri'),
              ),
              TextButton(
                onPressed: loading
                    ? null
                    : () => model.load(DemoScenario.empty),
                child: const Text('Boş sonuç'),
              ),
              TextButton(
                onPressed: loading
                    ? null
                    : () => model.load(DemoScenario.failure),
                child: const Text('Hata dene'),
              ),
              TextButton(
                onPressed: loading ? completeDemo : null,
                child: const Text('Yanıtı tamamla'),
              ),
            ],
          );
        },
      ),
    );
  }
}
