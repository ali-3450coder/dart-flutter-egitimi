import 'bridge.dart';

String classify(Object? input) => switch (input) {
  0 => 'sıfır',
  int value when value > 0 => 'pozitif: $value',
  Product(name: String name, affordable: true) => 'uygun: $name',
  (String name, int count) when count >= 0 => '$name: $count',
  _ => 'diğer',
};

void main() {
  for (final input in <Object?>[
    0,
    2,
    -1,
    Product('Çay', 8),
    Product('Kahve', 11),
    ('Su', 3),
    ('Su', -1),
    null,
  ]) {
    print(classify(input));
  }
}
