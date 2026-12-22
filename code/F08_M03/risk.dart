import 'dart:io';

import 'failure.dart';
import 'lines.dart';

void require(bool condition, String label) {
  if (!condition) throw StateError(label);
}

Stream<List<int>> filledBytes(int count, {bool newlines = false}) async* {
  while (count > 0) {
    final size = count < 1024 ? count : 1024;
    final chunk = List<int>.filled(size, newlines ? 10 : 120);
    if (!newlines) chunk[size - 1] = 10;
    yield chunk;
    count -= size;
  }
}

Future<int> consume(Stream<List<int>> source) async {
  var count = 0;
  await for (final line in frameLines(source)) {
    require(line.length <= maxLineBytes, 'line limit accepted4097');
    count++;
  }
  return count;
}

Future<void> expectLimit(Stream<List<int>> source, String label) async {
  try {
    await consume(source);
    throw StateError(label);
  } on InputFailure catch (error) {
    require(error.diagnostic == 'LIMIT', 'limit yerine başka hata');
  }
}

Future<void> verify() async {
  for (final size in [4095, 4096]) {
    for (final suffix in [
      <int>[],
      [10],
      [13, 10],
    ]) {
      final line = List<int>.filled(size, 120);
      require(
        await consume(Stream.fromIterable([line, suffix])) == 1,
        'line eşik',
      );
    }
  }
  await expectLimit(
    Stream.value(List<int>.filled(4097, 120)),
    'line limit accepted4097',
  );
  for (final size in [maxFileBytes - 1, maxFileBytes]) {
    await consume(filledBytes(size));
  }
  await expectLimit(filledBytes(maxFileBytes + 1), 'dosya limiti yok');
  for (final count in [maxLines - 1, maxLines]) {
    require(
      await consume(filledBytes(count, newlines: true)) == count,
      'satır sayısı eşik',
    );
  }
  await expectLimit(
    filledBytes(maxLines + 1, newlines: true),
    'satır sayısı limiti yok',
  );
  for (final limits in [
    [0, 1, 1],
    [1, 0, 1],
    [1, 1, 0],
  ]) {
    try {
      await frameLines(
        const Stream<List<int>>.empty(),
        lineLimit: limits[0],
        fileLimit: limits[1],
        linesLimit: limits[2],
      ).drain<void>();
      throw StateError('geçersiz limit kabul edildi');
    } on ArgumentError catch (error) {
      require(error.message == 'limit pozitif olmalı', 'iç limit hatası');
    }
  }
  print('RISK: byte4095/4096/4097; dosya10MiB±1; satır100000±1; iç limitler');
}

Future<void> main() async {
  try {
    await verify();
  } on StateError catch (error) {
    stdout.write('RED: ${error.message}\n');
    exitCode = 1;
  }
}
