import 'dart:collection';

class EventBuffer {
  EventBuffer(this.capacity) {
    if (capacity < 1) throw ArgumentError('Kapasite pozitif olmalı.');
  }

  final int capacity;
  final _events = Queue<String>();

  bool offer(String event) {
    if (_events.length >= capacity) return false;
    _events.addLast(event);
    return true;
  }

  String? take() {
    return _events.isEmpty ? null : _events.removeFirst();
  }
}
