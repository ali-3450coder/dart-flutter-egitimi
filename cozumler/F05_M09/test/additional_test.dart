import 'package:level_checks/levels.dart';
import 'package:test/test.dart';

void main() {
  group('ek kabul', () {
    test('işaret ve çevre boşluğu', () {
      expect(parseLevel('+7'), equals(7));
      expect(parseLevel(' 100 '), equals(100));
    });
    test('sayı gibi görünen metinler reddedilir', () {
      expect(() => parseLevel('1e2'), throwsA(isA<FormatException>()));
      expect(() => parseLevel('  '), throwsA(isA<FormatException>()));
    });
  });
}
