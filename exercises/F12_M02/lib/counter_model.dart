import 'package:flutter/foundation.dart';

class CounterModel extends ChangeNotifier {
  int _count = 0;
  int get count => _count;

  void increment() {
    if (_count == 3) return;
    _count += 1;
    // TODO: Değişiklikten sonra dinleyicileri haberdar et.
  }

  void clear() {
    if (_count == 0) return;
    _count = 0;
    notifyListeners();
  }
}
