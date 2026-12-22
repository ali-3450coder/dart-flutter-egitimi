import 'dart:convert';
import 'dart:io';

import 'note_file.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

Future<void> expectFormat(Future<void> Function() action) async {
  var rejected = false;
  try {
    await action();
  } on FormatException {
    rejected = true;
  }
  check(rejected, 'Bozuk girdi reddedilmeli');
}

Future<void> main() async {
  final root = await Directory.systemTemp.createTemp('egitim_f13_m01_');
  try {
    final file = File('${root.path}/note.json');
    final first = NoteFile(file);
    check(await first.read() == null, 'Eksik dosya varsayılanı');
    await first.write('İlk not');
    check(await NoteFile(file).read() == 'İlk not', 'Yeni nesne dosyayı okur');
    await expectFormat(() => first.write('   '));
    check(await first.read() == 'İlk not', 'Geçersiz yazma eski veriyi korur');
    final worker = Platform.script.resolve('worker.dart').toFilePath();
    final writer = await Process.run(
      Platform.resolvedExecutable,
      [worker, 'write', file.path],
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    check(writer.exitCode == 0, 'Yazıcı süreç: ${writer.stderr}');
    check(writer.stdout.toString().startsWith('WRITE:'), 'Yazıcı işareti');
    final reader = await Process.run(
      Platform.resolvedExecutable,
      [worker, 'read', file.path],
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    check(reader.exitCode == 0, 'Okuyucu süreç: ${reader.stderr}');
    check(
      reader.stdout.toString().contains('Çevrimdışı öğreniyorum — İstanbul'),
      'Ayrı süreç Türkçe veriyi okur',
    );
    final writerPid = int.parse(writer.stdout.toString().trim().split(':')[1]);
    final readerPid = int.parse(reader.stdout.toString().trim().split(':')[1]);
    check(writerPid != pid && readerPid != pid, 'Gerçek alt süreç');
    for (final malformed in [
      '{',
      '[]',
      '{}',
      '{"text":null}',
      '{"text":3}',
      '{"text":" "}',
    ]) {
      await file.writeAsString(malformed, encoding: utf8);
      await expectFormat(() async {
        await first.read();
      });
      check(
        await file.readAsString(encoding: utf8) == malformed,
        'Hatalı okuma dosyayı değiştirmez',
      );
    }
    final folderAsFile = NoteFile(File(root.path));
    var ioRejected = false;
    try {
      await folderAsFile.write('not');
    } on FileSystemException {
      ioRejected = true;
    }
    check(ioRejected, 'Dizin dosya gibi yazılamaz');
    await first.write('Yeni not');
    check(await first.read() == 'Yeni not', 'Bozuk dosyadan açık overwrite');
  } finally {
    await root.delete(recursive: true);
  }
  check(!await root.exists(), 'Fixture temizlendi');
  print(
    'PASS: file, new-instance, separate-process, UTF-8, invalid, I/O, cleanup',
  );
}
