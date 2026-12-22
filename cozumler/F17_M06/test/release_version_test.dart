import 'package:flutter_test/flutter_test.dart';
import 'package:signing_lab/release_version.dart' as version;

void main() {
  test('artan surum kodu kabul edilir', () {
    expect(version.canPublish(previousCode: 17, candidateCode: 18), isTrue);
  });

  test('ayni surum kodu reddedilir', () {
    expect(version.canPublish(previousCode: 18, candidateCode: 18), isFalse);
  });

  test('eski surum kodu reddedilir', () {
    expect(version.canPublish(previousCode: 18, candidateCode: 17), isFalse);
  });
}
