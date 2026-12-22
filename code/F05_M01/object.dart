void describe(Object failure) {
  print(failure is Exception);
  print(failure is Error);
}

void main() {
  final failure = FormatException('Adet tam sayı olmalı');
  describe(failure);
  print(failure.message);
  print('Nesne oluşturuldu, akış devam etti');
}
