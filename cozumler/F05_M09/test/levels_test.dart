import 'dart:io';

import 'package:level_checks/levels.dart';
import 'package:test/test.dart';

void main() {
  group('parseLevel sözleşmesi', () {
    test('iki sınır ve çevre boşluğu kabul edilir', () {
      expect(parseLevel('0'), equals(0));
      expect(parseLevel('100'), equals(100));
      expect(parseLevel(' 42 '), equals(42));
    });

    test('metin ve aralık retleri ayrıdır', () {
      expect(() => parseLevel(''), throwsA(isA<FormatException>()));
      expect(() => parseLevel('4.2'), throwsA(isA<FormatException>()));
      expect(() => parseLevel('-1'), throwsA(isA<RangeError>()));
      expect(() => parseLevel('101'), throwsA(isA<RangeError>()));
    });
  });

  group('loadLevel dosya sınırı', () {
    late Directory root;
    late File file;

    setUp(() {
      root = Directory('.dart_tool').createTempSync('level_test_');
      file = File.fromUri(root.uri.resolve('level.txt'));
    });

    tearDown(() {
      root.deleteSync(recursive: true);
    });

    test('geçerli dosya okunur', () {
      file.writeAsStringSync('100');
      expect(loadLevel(file), equals(100));
    });

    test('bozuk metin dosya içeriğini değiştirmez', () {
      file.writeAsStringSync('bozuk İ😀');
      final before = file.readAsBytesSync();
      expect(() => loadLevel(file), throwsA(isA<FormatException>()));
      expect(file.readAsBytesSync(), orderedEquals(before));
    });

    test('eksik dosya I/O hatasıdır', () {
      expect(file.existsSync(), isFalse);
      expect(() => loadLevel(file), throwsA(isA<FileSystemException>()));
    });

    test('bozuk UTF-8 değiştirilmeden reddedilir', () {
      file.writeAsBytesSync([0xff]);
      expect(() => loadLevel(file), throwsA(isA<FormatException>()));
      expect(file.readAsBytesSync(), orderedEquals([0xff]));
    });
  });
}
