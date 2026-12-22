import 'package:level_checks/levels.dart';
import 'package:test/test.dart';

void main() {
  test('başlangıç', () {
    expect(parseLevel('42'), equals(42));
  });
}
