import 'package:flutter_test/flutter_test.dart';
import 'package:policy_lab/main.dart';

void main() {
  test('cerezsiz istek omit kullanir', () {
    expect(credentialMode(false), 'omit');
  });

  test('cerezli istek include kullanir', () {
    expect(credentialMode(true), 'include');
  });
}
