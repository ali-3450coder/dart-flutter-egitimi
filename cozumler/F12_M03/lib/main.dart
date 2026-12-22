import 'package:flutter/material.dart';

import 'counter_scope.dart';

void main() => runApp(const InheritedLab());

class InheritedLab extends StatefulWidget {
  const InheritedLab({super.key});

  @override
  State<InheritedLab> createState() => _InheritedLabState();
}

class _InheritedLabState extends State<InheritedLab> {
  int _count = 0;

  void _increment() => setState(() => _count += 1);
  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final outside = CounterScope.maybeOf(context);
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('InheritedWidget laboratuvarı')),
        body: Column(
          children: [
            Text(
              outside == null
                  ? 'Üst context: kapsam yok'
                  : 'Üst context: kapsam var',
            ),
            Text('Sahip: $_count'),
            TextButton(
              onPressed: _rebuild,
              child: const Text('Aynı veriyle kur'),
            ),
            CounterScope(
              count: _count,
              onIncrement: _increment,
              child: const CounterPanel(),
            ),
          ],
        ),
      ),
    );
  }
}

class CounterPanel extends StatelessWidget {
  const CounterPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = CounterScope.of(context);
    return Column(
      children: [
        Text('Tüketici: ${scope.count}'),
        const CounterBadge(),
        TextButton(onPressed: scope.onIncrement, child: const Text('Artır')),
        CounterScope(
          count: 99,
          onIncrement: scope.onIncrement,
          child: const NestedCount(),
        ),
      ],
    );
  }
}

class NestedCount extends StatelessWidget {
  const NestedCount({super.key});

  @override
  Widget build(BuildContext context) {
    return Text('İç kapsam: ${CounterScope.of(context).count}');
  }
}

class CounterBadge extends StatelessWidget {
  const CounterBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Text('Rozet: ${CounterScope.of(context).count}');
  }
}
