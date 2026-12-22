// Not: worker.py'nin yerine geçmez. worker.py Linux'a özgü ham socket +
// signal.signal(SIGTERM, ...) mantığını kullanır ve Windows'ta WSL/Ubuntu
// üzerinden doğrulanır (bkz. verify.py, run_linux.py). Bu dosya aynı iki
// davranışı — döngü adresinde cevap verme ve sentetik sır dosyasının
// cevaba/günlüğe sızmaması — Dart `dart:io` HttpServer ile uygular.
//
// SIGTERM kısmı Windows'ta farklı davranır:
// `ProcessSignal.sigterm.watch()` abone olma anında asenkron olarak
// `SignalException (errno 50, "İstek desteklenmiyor" / WSAEOPNOTSUPP)` ile
// reddedilir. Bu, worker.py'nin Linux'ta yakaladığı gerçek SIGTERM ile aynı
// davranış DEĞİLDİR — PLATFORM SINIRI olarak burada not edilir. Bu dosya hatayı
// `onError` ile yakalar ve Windows'ta da çalışan SIGINT'e (Ctrl+C) düşer.
import 'dart:async';
import 'dart:io';

Future<HttpServer> startWorker(String secretPath) async {
  final secret = await File(secretPath).readAsBytes();
  if (secret.isEmpty) {
    throw StateError('Yerel test dosyası boş.');
  }
  // secret değişkeni yalnız boş dosyayı reddetmek için okunur; aşağıdaki
  // sunucu yanıtı veya herhangi bir print/stderr çağrısı bu baytları taşımaz.
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    request.response.write('ready');
    await request.response.close();
  });
  return server;
}

/// SIGTERM'i dener; bu platformda desteklenmiyorsa (bkz. yukarıdaki not)
/// stderr'e tek satır platform uyarısı yazar ve SIGINT'e düşer. Her iki
/// sinyalde de [onShutdown] tam olarak bir kez çağrılır.
void watchShutdown(FutureOr<void> Function() onShutdown) {
  var fired = false;
  Future<void> fire() async {
    if (fired) return;
    fired = true;
    await onShutdown();
  }

  ProcessSignal.sigterm.watch().listen(
    (_) => fire(),
    onError: (Object error) {
      stderr.writeln('SIGTERM desteklenmiyor (PLATFORM SINIRI): $error');
      stderr.writeln('SIGINT (Ctrl+C) ile kontrollü kapanışa düşülüyor.');
      ProcessSignal.sigint.watch().listen((_) => fire());
    },
  );
}

Future<void> main(List<String> args) async {
  final secretPath = Platform.environment['APP_SECRET_FILE'];
  if (secretPath == null) {
    stderr.writeln('APP_SECRET_FILE ayarlı değil.');
    exitCode = 1;
    return;
  }
  final server = await startWorker(secretPath);
  print('READY ${server.port}');
  final done = Completer<void>();
  watchShutdown(() async {
    await server.close(force: true);
    done.complete();
  });
  await done.future;
}
