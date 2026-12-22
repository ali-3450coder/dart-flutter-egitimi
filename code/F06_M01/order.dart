import 'dart:async';

void main() {
  print('senkron: başlangıç');
  Timer.run(() {
    print('olay: A');
    scheduleMicrotask(() => print('microtask: A içinden'));
  });
  scheduleMicrotask(() {
    print('microtask: 1');
    scheduleMicrotask(() => print('microtask: 3'));
  });
  scheduleMicrotask(() => print('microtask: 2'));
  Timer.run(() => print('olay: B'));
  print('senkron: bitiş');
}
