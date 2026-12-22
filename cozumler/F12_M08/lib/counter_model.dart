import 'package:flutter/foundation.dart';

class CounterSnapshot {
  const CounterSnapshot({required this.primary, required this.secondary});
  final int primary;
  final int secondary;
}

class CounterModel extends ChangeNotifier {
  CounterSnapshot _state = const CounterSnapshot(primary: 0, secondary: 0);
  CounterSnapshot get state => _state;

  void incrementPrimary() => _replace(
    CounterSnapshot(primary: _state.primary + 1, secondary: _state.secondary),
  );

  void incrementSecondary() => _replace(
    CounterSnapshot(primary: _state.primary, secondary: _state.secondary + 1),
  );

  void reset() => _replace(const CounterSnapshot(primary: 0, secondary: 0));

  void publishSameValues() => _replace(
    CounterSnapshot(primary: _state.primary, secondary: _state.secondary),
  );

  void _replace(CounterSnapshot next) {
    if (next.primary == _state.primary && next.secondary == _state.secondary) {
      return;
    }
    _state = next;
    notifyListeners();
  }
}
