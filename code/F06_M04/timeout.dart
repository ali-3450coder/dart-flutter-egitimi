import 'dart:async';

Future<void> main() async {
  final source = Completer<String>();
  try {
    await source.future.timeout(Duration.zero);
  } on TimeoutException {
    print('bekleme sınırı doldu');
  }
  print('kaynak tamam mı: ${source.isCompleted}');
  source.complete('asıl sonuç');
  print(await source.future);

  final lateSource = Completer<String>();
  final fallback = Completer<String>();
  final started = Completer<void>();
  final limited = lateSource.future.timeout(
    Duration.zero,
    onTimeout: () {
      print('yedek başladı');
      started.complete();
      return fallback.future;
    },
  );
  await started.future;
  lateSource.complete('geç asıl sonuç');
  print('asıl iş sonradan tamamlandı');
  fallback.complete('yedek sonuç');
  print(await limited);
  print(await lateSource.future);
}
