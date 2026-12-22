import 'dart:convert';
import 'dart:io';

import 'protection.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

Future<void> main() async {
  requireWindows(Platform.operatingSystem);
  final directory = Directory.systemTemp.createTempSync('f13_m07_');
  final file = File('${directory.path}/fixture.blob');
  // Gerçek token/anahtar değil; kaynakta açıkça bulunan test girdisi.
  const fixture = 'Eğitim-fixture-İı-123';
  final adapter = FixtureProtection(File('dpapi.ps1').absolute.path);
  try {
    check(await adapter.invoke('protect', file, fixture), 'Protect sonucu');
    final protected = file.readAsBytesSync();
    check(protected.isNotEmpty, 'Blob boş olmamalı');
    check(
      !utf8.decode(protected, allowMalformed: true).contains(fixture),
      'Plaintext saklanmamalı',
    );
    // Her invoke yeni PowerShell süreci açar; decryption ayrı süreçtedir.
    check(
      await adapter.invoke('verify', file, fixture),
      'Ayrı süreç roundtrip',
    );
    check(
      !await adapter.invoke('verify', file, 'yanlış-fixture'),
      'Yanlış beklenen',
    );
    print(
      'PASS: Windows DPAPI CurrentUser, separate-process roundtrip, mismatch',
    );
    final changed = List<int>.from(protected);
    changed[0] = changed[0] ^ 255;
    file.writeAsBytesSync(changed, flush: true);
    try {
      await adapter.invoke('verify', file, fixture);
      throw StateError('Bozuk blob reddedilmeli');
    } on ProtectionFailure catch (error) {
      check(error.exitCode == 20, 'DPAPI hata kodu');
    }
    check(file.readAsBytesSync()[0] == changed[0], 'Hata blobu ezmemeli');
    file.writeAsBytesSync(protected, flush: true);
    check(
      await adapter.invoke('verify', file, fixture),
      'İyi blob geri yükleme',
    );
    for (final os in ['linux', 'macos', 'android', 'ios', 'web']) {
      try {
        requireWindows(os);
        throw StateError('Desteklenmeyen platform reddedilmeli');
      } on UnsupportedError catch (error) {
        check(
          error.message == 'DPAPI yalnız Windows için destekleniyor',
          'Fail closed',
        );
      }
    }
    print(
      'PASS: changed ciphertext rejected, no fallback, unsupported boundary',
    );
    file.deleteSync();
    check(!file.existsSync(), 'Fixture dosyası silinmeli');
    try {
      await adapter.invoke('verify', file, fixture);
      throw StateError('Eksik blob reddedilmeli');
    } on ProtectionFailure catch (error) {
      check(error.exitCode == 20, 'Eksik dosya hata kodu');
    }
    check(!file.existsSync(), 'Eksik dosya fallback ile oluşmamalı');
    print('PASS: missing blob rejected, no implicit recreation, cleanup');
  } finally {
    directory.deleteSync(recursive: true);
  }
}
