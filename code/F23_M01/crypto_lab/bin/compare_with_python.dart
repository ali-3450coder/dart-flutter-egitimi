import 'dart:convert';
import 'dart:io';

import 'package:crypto_lab/crypto_lab.dart';

/// [hash_demo.py](../../hash_demo.py)'yi gerçekten çalıştırır, onun bastığı
/// `SHA-256(abc)` hex digest'ini okur ve `package:crypto` ile Dart'ta
/// hesaplanan aynı değerle karşılaştırır. Beklenen hex metni burada sabit
/// yazılmaz; iki ayrı süreç/dilin aynı girdide aynı özeti ürettiği ölçülerek
/// gösterilir.
Future<void> main() async {
  final scriptUri = Platform.script.resolve('../../hash_demo.py');
  final scriptPath = scriptUri.toFilePath();
  if (!File(scriptPath).existsSync()) {
    stderr.writeln('hash_demo.py bulunamadı: $scriptPath');
    exitCode = 1;
    return;
  }

  final result = await Process.run(
    'python',
    ['-X', 'utf8', '-B', scriptPath],
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );

  if (result.exitCode != 0) {
    stderr.writeln(
      'Python betiği başarısız (exit ${result.exitCode}): ${result.stderr}',
    );
    exitCode = 1;
    return;
  }

  final output = result.stdout as String;
  final match = RegExp(r'SHA-256:\s*([0-9a-f]{64})').firstMatch(output);
  if (match == null) {
    stderr.writeln('Python çıktısında SHA-256 satırı bulunamadı:\n$output');
    exitCode = 1;
    return;
  }

  final pythonDigest = match.group(1)!;
  final dartDigest = sha256Hex('abc');

  print('Python hashlib SHA-256(abc): $pythonDigest');
  print('Dart package:crypto SHA-256(abc): $dartDigest');

  if (pythonDigest == dartDigest) {
    print(
      'Aynı girdi (abc baytları), aynı hex digest: Python ve Dart eşleşti.',
    );
  } else {
    stderr.writeln('UYUŞMAZLIK: Python ve Dart özetleri farklı üretti.');
    exitCode = 1;
  }
}
