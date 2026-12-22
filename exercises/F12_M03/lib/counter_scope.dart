import 'package:flutter/widgets.dart';

class CounterScope extends InheritedWidget {
  const CounterScope({
    super.key,
    required this.count,
    required this.onIncrement,
    required super.child,
  });

  final int count;
  final VoidCallback onIncrement;

  static CounterScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CounterScope>();
  }

  static CounterScope of(BuildContext context) {
    final scope = maybeOf(context);
    if (scope == null) {
      throw FlutterError(
        'CounterScope bulunamadı: context kapsamın altında olmalı.',
      );
    }
    return scope;
  }

  @override
  bool updateShouldNotify(CounterScope oldWidget) {
    // TODO: Tüketicilerin okuduğu alanları eski yapılandırmayla karşılaştır.
    return false;
  }
}
