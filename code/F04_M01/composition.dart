import 'counter.dart';

class CounterView {
  final Counter counter;

  CounterView(this.counter);

  String render() => 'Görünüm | ${counter.describe()}';
}

void main() {
  final counter = Counter('Çay');
  final view = CounterView(counter);
  print(view.render());
  counter.add(2);
  print(view.render());
  print(identical(counter, view.counter));
}
