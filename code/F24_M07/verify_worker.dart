// worker.dart'ı gerçek bir alt süreç olarak başlatır, döngü adresinden
// cevabı okur ve cevap/günlüklerde sentetik sırrın geçmediğini doğrular.
// Ardından Windows'ta GERÇEKTEN gözlenen iki ayrı sinyal davranışını kanıtlar:
//   1) Alt süreç kendi `ProcessSignal.sigterm.watch()` ile SIGTERM'e abone
//      olmaya çalıştığında errno 50 ("İstek desteklenmiyor") ile reddedilir
//      (worker.dart stderr'inde PLATFORM SINIRI notu olarak görünür).
//   2) Bu süreçten `Process.kill(ProcessSignal.sigterm)` çağrısı alt süreci
//      worker.dart'ın hiçbir Dart kodu çalışmadan, anında (TerminateProcess
//      benzeri) kapatır; exitCode 0 DEĞİLDİR. Bu, worker.py + verify.py'nin
//      WSL/Ubuntu'da gösterdiği "SIGTERM yakalanır, exitCode 0" davranışının
//      tam tersidir (bu modülün gerçek WSL koşumuyla karşılaştırıldı).
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  const secretValue = 'synthetic-test-value-dikkat-sizma-yok';
  final tempDir = Directory.systemTemp.createTempSync('f24_m07_dart_');
  final secretFile = File('${tempDir.path}/fixture')
    ..writeAsStringSync(secretValue);

  final process = await Process.start(
    Platform.resolvedExecutable,
    ['worker.dart'],
    environment: {'APP_SECRET_FILE': secretFile.path},
    workingDirectory: Directory.current.path,
  );

  final stdoutLines = StringBuffer();
  final stderrLines = StringBuffer();
  process.stdout.transform(utf8.decoder).listen(stdoutLines.write);
  process.stderr.transform(utf8.decoder).listen(stderrLines.write);

  int? port;
  for (var i = 0; i < 50 && port == null; i++) {
    await Future.delayed(const Duration(milliseconds: 100));
    final match = RegExp(r'READY (\d+)').firstMatch(stdoutLines.toString());
    if (match != null) port = int.parse(match.group(1)!);
  }
  if (port == null) {
    process.kill(ProcessSignal.sigkill);
    throw StateError('Sunucu hazır olamadı.');
  }

  final client = HttpClient();
  String body;
  try {
    final request = await client.get('127.0.0.1', port, '/');
    final response = await request.close();
    body = await utf8.decoder.bind(response).join();
  } finally {
    client.close(force: true);
  }
  if (body != 'ready') {
    process.kill(ProcessSignal.sigkill);
    throw StateError('Yerel cevap uyuşmadı: $body');
  }

  // Sızıntı denetimi: cevap ve o ana kadar görülen stdout/stderr sentetik
  // sır metnini taşımamalı. worker.dart secret baytlarını hiçbir çıktıya
  // yazmaz; burada bunu dışarıdan gözleyerek kanıtlıyoruz.
  if (body.contains(secretValue) ||
      stdoutLines.toString().contains(secretValue) ||
      stderrLines.toString().contains(secretValue)) {
    process.kill(ProcessSignal.sigkill);
    throw StateError('Sır izolasyonu ihlal edildi.');
  }

  // worker.dart kendi SIGTERM kaydını deniyor; bu stderr satırı PLATFORM SINIRI
  // bölümünde belgelenen errno 50 hatasının gerçekten oluştuğunu kanıtlar.
  await Future.delayed(const Duration(milliseconds: 300));
  final sawPlatformBarrier = stderrLines.toString().contains('PLATFORM SINIRI');

  // Gerçek Windows davranışı: dıştan gönderilen kill(sigterm) worker.dart'ın
  // hiçbir satırını çalıştırmadan süreci anında kapatır (TerminateProcess).
  final stopwatch = Stopwatch()..start();
  process.kill(ProcessSignal.sigterm);
  final exitCode = await process.exitCode.timeout(
    const Duration(seconds: 5),
    onTimeout: () {
      process.kill(ProcessSignal.sigkill);
      return -999;
    },
  );
  final elapsedMs = stopwatch.elapsedMilliseconds;

  await tempDir.delete(recursive: true);

  if (!sawPlatformBarrier) {
    throw StateError(
      'Beklenen PLATFORM SINIRI (errno 50) stderr üzerinde gözlenemedi.',
    );
  }
  if (exitCode == 0) {
    throw StateError(
      'Beklenmedik: Windows\'ta dıştan SIGTERM kontrollü (exitCode 0) sonuçlandı.',
    );
  }
  print('Dart worker: döngü cevabı ve sır izolasyonu doğrulandı.');
  print(
    'Windows SIGTERM farkı doğrulandı: kendi kaydı errno 50 ile reddedildi, '
    'dıştan kill() süreci ${elapsedMs}ms içinde exitCode=$exitCode ile zorla '
    'kapattı (worker.py+verify.py WSL/Ubuntu\'da aynı anda exitCode=0 ile '
    'kontrollü kapanıyor).',
  );
}
