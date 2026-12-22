import 'package:flutter/material.dart';

import 'catalog_service.dart';
import 'catalog_repository.dart';
import 'catalog_view_model.dart';

void main() => runApp(const CatalogLab());

class CatalogLab extends StatefulWidget {
  const CatalogLab({super.key});

  @override
  State<CatalogLab> createState() => _CatalogLabState();
}

class _CatalogLabState extends State<CatalogLab> {
  final CatalogViewModel _model = CatalogViewModel(
    CatalogRepository(MemoryCatalogService()),
  );

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Katalog katmanları')),
        body: ListenableBuilder(
          listenable: _model,
          builder: (context, child) {
            return Column(
              children: [
                const Text('Kaynak: gömülü bellek; ağ/DB yok'),
                Text('Görünen ürün: ${_model.products.length}'),
                TextButton(
                  onPressed: _model.readCatalog,
                  child: const Text('Kataloğu oku'),
                ),
                for (final product in _model.products)
                  Text(
                    '${product.name}: ${product.priceLira.toStringAsFixed(2)} TL',
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
