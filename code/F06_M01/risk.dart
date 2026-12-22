import 'dart:async';

void main() {
  var ready = false;
  Timer.run(() {
    ready = true;
    print('olayda hazır: $ready');
  });
  print('hemen hazır: $ready');

  var count = 0;
  void step() {
    count++;
    if (count < 3) {
      scheduleMicrotask(step);
    }
  }

  Timer.run(() => print('olay geldiğinde microtask sayısı: $count'));
  scheduleMicrotask(step);
}
