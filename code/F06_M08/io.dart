import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final home = Directory.fromUri(Platform.script.resolve('.'));
  final temporary = await home.createTemp('io_');
  final text = List<String>.filled(256, 'Öğrenci: ölçüm 🔬\n').join();
  final expected = utf8.encode(text);
  final samples = <int>[];
  try {
    final file = File.fromUri(temporary.uri.resolve('payload.txt'));
    await file.writeAsBytes(expected);
    await file.readAsBytes();
    final watch = Stopwatch();
    for (var attempt = 0; attempt < 5; attempt++) {
      watch.reset();
      watch.start();
      final actual = await file.readAsBytes();
      watch.stop();
      if (actual.length != expected.length)
        throw StateError('byte sayısı yanlış');
      for (var index = 0; index < expected.length; index++) {
        if (actual[index] != expected[index]) throw StateError('byte farkı');
      }
      if (utf8.decode(actual) != text) throw StateError('UTF-8 farkı');
      samples.add(watch.elapsedMicroseconds);
    }
  } finally {
    await temporary.delete(recursive: true);
  }
  final ordered = List<int>.of(samples)..sort();
  print(
    jsonEncode({
      'bytes': expected.length,
      'repetitions': samples.length,
      'read_us': samples,
      'median_us': ordered[ordered.length ~/ 2],
      'cleaned': !await temporary.exists(),
    }),
  );
}
