import 'package:flutter_test/flutter_test.dart';
import 'package:signing_lab/release_version.dart' as version;
import '../tool/version_ceiling.dart' as ceiling;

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

  test('Play versionCode ust siniri (2100000000) dahil, disi degil', () {
    // canPublish artışı kontrol eder; bu, Play'in kabul ettiği mutlak
    // aralığı hiç bilmez. 18 → 2100000000 canPublish için geçerli bir
    // artıştır ama aday kodun kendisi hâlâ Play'in belgelenen üst sınırını
    // aşmamalıdır.
    expect(
      version.canPublish(previousCode: 18, candidateCode: 2100000000),
      isTrue,
    );
    expect(ceiling.isValidVersionCode(2100000000), isTrue);
    expect(ceiling.isValidVersionCode(2100000001), isFalse);
    expect(ceiling.isValidVersionCode(0), isFalse);
    expect(ceiling.isValidVersionCode(-1), isFalse);
  });
}
