import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: CatalogPage()));

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});
  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final input = TextEditingController();
  final selected = <String>{};
  final products = ['Kahve', for (var i = 1; i <= 12; i++) 'Çay $i'];
  String query = '';
  bool loading = false;

  Future<void> applyFilter() async {
    FocusScope.of(context).unfocus();
    input.text.trim(); // TODO: sonucu requested değişkeninde yakala.
    setState(() => loading = true);
    // Yalnız test edilecek sonlu gecikme; gerçek ağ isteği değildir.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() {
      query = ""; // TODO: yakalanan requested değerini uygula.
      loading = false;
    });
  }

  void toggle(String product) {
    setState(() {
      if (!selected.add(product)) selected.remove(product);
    });
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = products
        .where((product) => product.contains(query))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Widget test laboratuvarı')),
      body: Column(
        children: [
          TextField(
            key: const ValueKey('query'),
            controller: input,
            decoration: const InputDecoration(labelText: 'Ürün ara'),
          ),
          ElevatedButton(
            key: const ValueKey('apply'),
            onPressed: loading ? null : applyFilter,
            child: const Text('Filtrele'),
          ),
          Text('Seçilen: ${selected.length}', key: const ValueKey('selection')),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    key: const ValueKey('products'),
                    children: [
                      for (final product in visible)
                        ListTile(
                          key: ValueKey('row-$product'),
                          title: Text(product),
                          trailing: Checkbox(
                            value: selected.contains(product),
                            onChanged: (_) => toggle(product),
                          ),
                        ),
                      if (visible.isEmpty) const Text('Sonuç yok'),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
