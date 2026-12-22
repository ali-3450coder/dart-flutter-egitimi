import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class ContextProbe extends StatelessWidget {
  const ContextProbe({required this.repaired, super.key});
  final bool repaired;

  @override
  Widget build(BuildContext context) {
    final outer = Theme.of(context).colorScheme;
    return Theme(
      data: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
      ),
      child: Builder(
        builder: (innerContext) {
          final chosen = repaired ? Theme.of(innerContext).colorScheme : outer;
          return ColoredBox(
            key: const ValueKey('probe'),
            color: chosen.primary,
          );
        },
      ),
    );
  }
}

void main() {
  testWidgets('üst context yerel temayı kaçırır; alt context onarır', (
    tester,
  ) async {
    final root = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
    );
    final local = ColorScheme.fromSeed(seedColor: Colors.orange);
    await tester.pumpWidget(
      MaterialApp(theme: root, home: const ContextProbe(repaired: false)),
    );
    var box = tester.widget<ColoredBox>(find.byKey(const ValueKey('probe')));
    expect(box.color, root.colorScheme.primary);
    expect(box.color, isNot(local.primary));
    await tester.pumpWidget(
      MaterialApp(theme: root, home: const ContextProbe(repaired: true)),
    );
    box = tester.widget<ColoredBox>(find.byKey(const ValueKey('probe')));
    expect(box.color, local.primary);
    debugPrint('THEME CONTEXT: outer mismatch -> inner repaired');
  });
}
