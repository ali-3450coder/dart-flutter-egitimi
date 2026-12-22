import 'dart:async';

Future<void> main() {
  return Future<int>.error(FormatException('kaynak'))
      .then<String>(
        (value) => 'Sayı: $value',
        onError: (Object error) {
          print('kaynak hatası: ${error.runtimeType}');
          return 'yedek';
        },
      )
      .then<String>(
        (value) {
          print('kurtarıldı: $value');
          throw StateError('dönüşüm');
        },
        onError: (Object error) {
          print('bu onError çalışmaz');
          return 'yanlış';
        },
      )
      .catchError((Object error, StackTrace stack) {
        print('filtre kabul etmedi');
        return 'yanlış';
      }, test: (Object error) => error is FormatException)
      .catchError((Object error, StackTrace stack) {
        print('aşağıda yakalandı: ${error.runtimeType}');
        return 'onarılmış';
      })
      .then<void>((value) => print('sonuç: $value'));
}
