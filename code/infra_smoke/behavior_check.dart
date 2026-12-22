import 'dart:convert';
import 'dart:io';

// Assertion'lara bağlı kalmadan gerçek alt süreç davranışını sınar.
Future<void> main() async {
  final file = File.fromUri(Platform.script.resolve('main.dart'));
  for (final sample in ['Çağrı ŞİĞÖÜç\n', '\n']) {
    final process = await Process.start(Platform.resolvedExecutable, [
      file.path,
    ]);
    process.stdin.encoding = utf8;
    process.stdin.write(sample);
    await process.stdin.close();
    final output = process.stdout.transform(utf8.decoder).join();
    final errors = process.stderr.transform(utf8.decoder).join();
    final code = await process.exitCode;
    final text = await output;
    final error = await errors;
    if (sample.trim().isNotEmpty) {
      if (code != 0 || text != 'Ad:\nMerhaba, Çağrı ŞİĞÖÜç!\n') {
        throw StateError('UTF-8 round trip failed: $code $text');
      }
    } else if (code != 0 || text != 'Ad:\nGirdi boş; işlem yapılmadı.\n') {
      throw StateError('Empty input behavior failed: $code / $text / $error');
    }
  }
  stdout.writeln('2/2 davranış kontrolü geçti.');
}
