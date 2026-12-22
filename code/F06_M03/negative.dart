import 'dart:async';

Future<void> fail() async {
  await Future<void>.delayed(Duration.zero);
  throw StateError('sahipsiz hata');
}

Future<void> main() async {
  try {
    unawaited(fail());
  } catch (error) {
    print('bu catch asenkron hatayı yakalayamaz');
  }
  print('çağrı tamam, iş tamam değil');
}
