int total(int count) {
  if (count < 0) {
    throw ArgumentError.value(count, 'count', 'Negatif olamaz');
  }
  return count * 10;
}

void main(List<String> args) {
  final count = args.isEmpty ? 2 : int.parse(args.first);
  print('Toplam: ${total(count)}');
}
