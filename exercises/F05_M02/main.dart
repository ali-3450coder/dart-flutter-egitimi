void main(List<String> args) {
  final text = args.isEmpty ? '12' : args.first;
  // Öğrenci kopyasında yalnız FormatException ele alınacak.
  final value = int.parse(text);
  print('Değer: $value');
  print('Deneme bitti');
}
