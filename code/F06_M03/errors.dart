import 'dart:async';

Future<String> readValue() async {
  await Future<void>.delayed(Duration.zero);
  throw FormatException('bozuk kayıt');
}

Future<String> load(bool cleanupFails) async {
  try {
    return await readValue();
  } catch (error, stack) {
    print('iç hata: ${error.runtimeType}');
    print(
      'stack readValue içeriyor: ${stack.toString().contains('readValue')}',
    );
    rethrow;
  } finally {
    print('temizlik');
    if (cleanupFails) {
      throw StateError('temizlik başarısız');
    }
  }
}

Future<void> reportInBackground() async {
  try {
    await readValue();
  } catch (error) {
    print('arka plan sahiplendi: ${error.runtimeType}');
  }
}

Future<void> main() async {
  for (final cleanupFails in [false, true]) {
    try {
      await load(cleanupFails);
    } catch (error) {
      print('dış hata: ${error.runtimeType}');
    }
  }
  final reporting = reportInBackground();
  unawaited(reporting);
  print('ana akış devam');
  await reporting;
}
