class Prefixer {
  final String prefix;

  Prefixer(this.prefix);

  String call(String input) => '$prefix$input';
}

List<String> convert(List<String> inputs, String Function(String) transform) =>
    [for (final input in inputs) transform(input)];

void main() {
  final prefixer = Prefixer('Merhaba ');
  print(prefixer('Dart'));
  final String Function(String) callback = prefixer;
  print(callback('Flutter'));
  print(convert(['A', 'B'], prefixer).join(','));
  final Object erased = prefixer;
  print(erased is Function);
}
