int total(String text) {
  final count = int.parse(text);
  if (count < 0) {
    throw ArgumentError.value(count, 'count', 'Negatif olamaz');
  }
  return count * 15;
}

int service(String text) {
  try {
    return total(text);
  } on FormatException {
    print('Servis biçim hatasını gözledi');
    rethrow;
  } finally {
    print('Servis denemesi bitti');
  }
}

void main(List<String> args) {
  final text = args.isEmpty ? '2' : args.first;
  try {
    final result = service(text);
    print('Tutar: $result');
  } on FormatException catch (e, s) {
    print('Tam sayı gir');
    print('Kaynak total: ${s.toString().contains('total (')}');
    print('Biçim türü: ${e.runtimeType}');
  } finally {
    print('Arayüz denemesi bitti');
  }
}
