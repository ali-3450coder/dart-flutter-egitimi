import 'package:sentinel_desk_demo/policy.dart';

void main() {
  const visible = {'a', 'b', 'c'};

  final ordered = visibleSources(['c', 'a'], visible);
  print('Sıra korunur: $ordered');

  final tooMany = visibleSources(['a', 'b', 'c', 'a', 'b'], visible);
  print('5 öneri (üst sınır 4) ve tekrar birlikte: $tooMany');

  final immutable = visibleSources(['a'], visible);
  try {
    immutable!.add('b');
    print('Eklendi (beklenmiyordu)');
  } on UnsupportedError catch (error) {
    print('Değiştirilemez liste korundu: $error');
  }
}
