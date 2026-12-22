import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'selection_model.dart';

void main() => runApp(const SelectionApp());

class SelectionApp extends StatelessWidget {
  const SelectionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SelectionModel>(
      create: (_) => SelectionModel(),
      child: const MaterialApp(home: SelectionPage()),
    );
  }
}

class SelectionPage extends StatelessWidget {
  const SelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seçim sepeti')),
      body: Builder(
        builder: (context) {
          // Görev: çizilen sayı değişimlerine abone olan erişimi seç.
          final model = context.read<SelectionModel>();
          return Column(
            children: [
              Text('Seçilen: ${model.count}'),
              TextButton(
                onPressed: () => context.read<SelectionModel>().add(),
                child: const Text('Ürün ekle'),
              ),
              TextButton(
                onPressed: () => context.read<SelectionModel>().reset(),
                child: const Text('Sıfırla'),
              ),
            ],
          );
        },
      ),
    );
  }
}
