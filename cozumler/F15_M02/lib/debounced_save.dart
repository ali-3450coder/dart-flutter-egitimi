import 'dart:async';

import 'package:flutter/foundation.dart';

class DebouncedSave extends ChangeNotifier {
  final Future<void> Function(String) write;
  Timer? _timer;
  int _generation = 0;
  bool _disposed = false;
  String status = 'idle';
  DebouncedSave(this.write);

  void submit(String text) {
    if (_disposed) throw StateError('disposed');
    final generation = ++_generation;
    _timer?.cancel();
    status = 'waiting';
    notifyListeners();
    _timer = Timer(const Duration(milliseconds: 300), () async {
      _timer = null;
      status = 'saving';
      notifyListeners();
      try {
        await write(text);
        if (!_disposed && generation == _generation) {
          status = 'saved';
          notifyListeners();
        }
      } catch (_) {
        if (!_disposed && generation == _generation) {
          status = 'error';
          notifyListeners();
        }
      }
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _timer?.cancel();
    super.dispose();
  }
}
