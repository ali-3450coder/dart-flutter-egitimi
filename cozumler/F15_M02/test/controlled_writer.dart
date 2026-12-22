import 'dart:async';

// Test double: depolama yapmaz; her sonucun ne zaman biteceğini test seçer.
class ControlledWriter {
  final values = <String>[];
  final pending = <Completer<void>>[];
  Future<void> call(String text) {
    values.add(text);
    final completer = Completer<void>();
    pending.add(completer);
    return completer.future;
  }
}
