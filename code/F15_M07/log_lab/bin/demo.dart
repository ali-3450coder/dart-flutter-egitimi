import 'dart:async';
import 'dart:convert';

import '../lib/product_log.dart';

void main() {
  final log = ProductLog();
  try {
    // Yalnız sentetik fixture; gerçek anahtar veya kullanıcı verisi yok.
    throw TimeoutException('fixture_secret_DO_NOT_LOG');
  } catch (error) {
    log.reportFailure(error, 1250);
  }
  log.recordFailure({'code': 'unexpected', 'latencyMs': 25});
  for (final line in log.lines) {
    print(line);
  }
  print(jsonEncode(log.metrics));
  print('Türkçe kontrol: Hata ayrıntısı kayda alınmadı.');
}
