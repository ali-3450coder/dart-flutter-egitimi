import 'dart:convert';
import 'dart:io';

class ProtectionFailure implements Exception {
  final int exitCode;
  const ProtectionFailure(this.exitCode);
}

void requireWindows(String operatingSystem) {
  // Alıştırma: güvenli sınırı bozan bu erken dönüşü düzelt.
  if (operatingSystem == 'web') return;
  if (operatingSystem != 'windows') {
    throw UnsupportedError('DPAPI yalnız Windows için destekleniyor');
  }
}

// Genel amaçlı vault değil; yalnız hassas olmayan fixture için DPAPI köprüsü.
class FixtureProtection {
  final String script;
  FixtureProtection(this.script);

  Future<bool> invoke(String action, File file, String fixture) async {
    requireWindows(Platform.operatingSystem);
    final systemRoot = Platform.environment['SystemRoot'];
    if (systemRoot == null) throw const ProtectionFailure(-1);
    final executable =
        '$systemRoot/System32/WindowsPowerShell/v1.0/powershell.exe';
    final process = await Process.start(executable, [
      '-NoProfile',
      '-NonInteractive',
      '-File',
      script,
    ], runInShell: false);
    final output = process.stdout.transform(utf8.decoder).join();
    final errors = process.stderr.transform(utf8.decoder).join();
    // Değer argv'ye veya loga yazılmaz; yalnız alt sürecin stdin akışına gider.
    process.stdin.encoding = utf8;
    process.stdin.write(
      jsonEncode({
        'action': action,
        'path': file.absolute.path,
        'fixture': fixture,
      }),
    );
    await process.stdin.close();
    final exit = await process.exitCode;
    final response = await output;
    final errorText = await errors;
    if (exit != 0 || errorText.isNotEmpty) throw ProtectionFailure(exit);
    final decoded = jsonDecode(response);
    if (decoded is! Map<String, dynamic>)
      throw const FormatException('Yanıt tipi');
    if (action == 'protect' && decoded['protected'] == true) return true;
    if (action == 'verify' && decoded['matches'] is bool) {
      return decoded['matches'] as bool;
    }
    throw const FormatException('Yanıt alanı');
  }
}
