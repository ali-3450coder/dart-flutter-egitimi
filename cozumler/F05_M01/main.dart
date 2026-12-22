int readScore(String text) {
  final score = int.tryParse(text);
  if (score == null) {
    throw FormatException('Puan tam sayı olmalı');
  }
  return score;
}

int ticketTotal(int count) {
  if (count < 0) {
    throw ArgumentError.value(count, 'count', 'Negatif olamaz');
  }
  return count * 15;
}

void placeOrder(String text) {
  final count = int.tryParse(text);
  if (count == null) {
    throw FormatException('Bilet adedi tam sayı olmalı');
  }
  print('Tutar: ${ticketTotal(count)}');
  print('Sipariş tamamlandı');
}

void main(List<String> args) {
  placeOrder(args.isEmpty ? '2' : args.first);
}
