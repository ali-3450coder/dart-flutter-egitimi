import 'package:flutter/foundation.dart';

class CounterModel extends ChangeNotifier {
  int _count = 0;
  int get count => _count;

  void increment() {
    if (_count == 3) return;
    _count += 1;
    notifyListeners();
  }

  void decrement() {
    if (_count == 0) return;
    _count -= 1;
    notifyListeners();
  }

  void clear() {
    if (_count == 0) return;
    _count = 0;
    notifyListeners();
  }
}
