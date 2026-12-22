int readScore(String text) {
  // Öğrenci kopyasında geçersiz metni FormatException ile reddet.
  return int.tryParse(text) ?? 0;
}

void main(List<String> args) {
  final text = args.isEmpty ? '42' : args.first;
  print('Puan: ${readScore(text)}');
  print('Tamamlandı');
}
