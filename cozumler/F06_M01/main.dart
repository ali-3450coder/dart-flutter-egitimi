import 'dart:async';

void main() {
  print('başla');
  Timer.run(() {
    print('olay');
    scheduleMicrotask(() => print('olay sonrası microtask'));
  });
  scheduleMicrotask(() => print('öncelikli microtask'));
  Timer.run(() => print('ikinci olay'));
  print('bitir');
}
