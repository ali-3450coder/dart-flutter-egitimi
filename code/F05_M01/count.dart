int readCount(String text) {
  final count = int.tryParse(text);
  if (count == null) {
    throw FormatException('Adet tam sayı olmalı');
  }
  return count;
}

void submit(String text) {
  print('Gönderim başladı');
  final count = readCount(text);
  print('Adet: $count');
}

void main(List<String> args) {
  submit(args.isEmpty ? '3' : args.first);
  print('Gönderim bitti');
}
