import 'package:flutter/material.dart';

void main() => runApp(const LiftingApp());

class LiftingApp extends StatelessWidget {
  const LiftingApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    home: Scaffold(body: SafeArea(child: OrderPanel())),
  );
}

class OrderPanel extends StatefulWidget {
  const OrderPanel({super.key});

  @override
  State<OrderPanel> createState() => _OrderPanelState();
}

class _OrderPanelState extends State<OrderPanel> {
  int quantity = 0;
  bool showEditor = true;

  void changeQuantity(int next) {
    if (next < 0 || next > 5 || next == quantity) return;
    setState(() => quantity = next);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Atölye bileti', style: TextStyle(fontSize: 24)),
        const Text(
          'Adet iki kardeşin ortak verisi; ayrıntı yalnız editörün görünümü.',
        ),
        const SizedBox(height: 16),
        OrderSummary(quantity: quantity),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              key: const ValueKey('reset'),
              onPressed: () => changeQuantity(0),
              child: const Text('Adedi sıfırla'),
            ),
            TextButton(
              key: const ValueKey('toggle'),
              onPressed: () => setState(() => showEditor = !showEditor),
              child: Text(showEditor ? 'Editörü gizle' : 'Editörü göster'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (showEditor)
          QuantityEditor(quantity: quantity, onQuantityChanged: changeQuantity)
        else
          const Text('Editör yok; ortak adet korunuyor.'),
      ],
    ),
  );
}

class OrderSummary extends StatelessWidget {
  const OrderSummary({required this.quantity, super.key});
  final int quantity;

  @override
  Widget build(BuildContext context) => Text(
    'Özet: $quantity bilet / ${quantity * 20} TL',
    style: Theme.of(context).textTheme.titleLarge,
  );
}

class QuantityEditor extends StatefulWidget {
  const QuantityEditor({
    required this.quantity,
    required this.onQuantityChanged,
    super.key,
  });
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  @override
  State<QuantityEditor> createState() => _QuantityEditorState();
}

class _QuantityEditorState extends State<QuantityEditor> {
  bool detailsOpen = false;
  late final int copiedQuantity;

  @override
  void initState() {
    super.initState();
    copiedQuantity = widget.quantity;
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Editör adedi: $copiedQuantity'),
      Wrap(
        spacing: 8,
        children: [
          FilledButton(
            key: const ValueKey('decrease'),
            onPressed: widget.quantity == 0
                ? null
                : () => widget.onQuantityChanged(widget.quantity - 1),
            child: const Text('Azalt'),
          ),
          FilledButton(
            key: const ValueKey('increase'),
            onPressed: widget.quantity == 5
                ? null
                : () => widget.onQuantityChanged(widget.quantity + 1),
            child: const Text('Artır'),
          ),
          TextButton(
            key: const ValueKey('details'),
            onPressed: () => setState(() => detailsOpen = !detailsOpen),
            child: Text(detailsOpen ? 'Ayrıntıyı kapat' : 'Ayrıntıyı aç'),
          ),
        ],
      ),
      if (detailsOpen) const Text('Bilet 20 TL; adet aralığı 0–5.'),
    ],
  );
}
