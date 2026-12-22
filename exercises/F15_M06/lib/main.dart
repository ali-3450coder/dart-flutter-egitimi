import 'package:flutter/material.dart';

void main() => runApp(const CounterApp());

class CounterApp extends StatefulWidget {
  const CounterApp({super.key});

  @override
  State<CounterApp> createState() => _CounterAppState();
}

class _CounterAppState extends State<CounterApp> {
  int count = 0;
  final incrementFocus = FocusNode(debugLabel: 'increment');
  final resetFocus = FocusNode(debugLabel: 'reset');

  void increment() => setState(() => count++);

  @override
  void dispose() {
    incrementFocus.dispose();
    resetFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(
        appBar: AppBar(title: const Text('Erişilebilir sayaç')),
        body: Center(
          child: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Sayaç: $count',
                  style: const TextStyle(
                    color: Color(0xffbdbdbd),
                    backgroundColor: Colors.white,
                  ),
                ),
                FocusTraversalOrder(
                  order: const NumericFocusOrder(1),
                  child: ElevatedButton(
                    key: const ValueKey('increment'),
                    focusNode: incrementFocus,
                    onPressed: increment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xffbdbdbd),
                      minimumSize: Size.zero,
                      fixedSize: const Size(144, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Semantics(
                      label: 'Sayacı artır',
                      value: '$count',
                      child: const ExcludeSemantics(child: Text('Artır')),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FocusTraversalOrder(
                  order: const NumericFocusOrder(2),
                  child: ElevatedButton(
                    key: const ValueKey('reset'),
                    focusNode: resetFocus,
                    onPressed: () => setState(() => count = 0),
                    child: const Text('Sıfırla'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
