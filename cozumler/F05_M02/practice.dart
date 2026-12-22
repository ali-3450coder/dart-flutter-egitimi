void main(List<String> args) {
  final text = args.isEmpty ? '12' : args.first;
  try {
    final value = int.parse(text);
    print('Değer: $value');
  } on FormatException {
    print('Tam sayı gir');
  } finally {
    print('Deneme bitti');
  }
}
