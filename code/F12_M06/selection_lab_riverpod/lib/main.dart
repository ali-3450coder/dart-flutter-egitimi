import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'selection_notifier.dart';

void main() => runApp(const ProviderScope(child: SelectionApp()));

class SelectionApp extends StatelessWidget {
  const SelectionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: SelectionPage());
  }
}

class SelectionPage extends ConsumerWidget {
  const SelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(selectionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Seçim sepeti (riverpod)')),
      body: Column(
        children: [
          Text('Seçilen: $count'),
          TextButton(
            onPressed: () => ref.read(selectionProvider.notifier).add(),
            child: const Text('Ürün ekle'),
          ),
          TextButton(
            onPressed: () => ref.read(selectionProvider.notifier).reset(),
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
  }
}
