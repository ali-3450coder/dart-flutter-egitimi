import 'package:flutter_test/flutter_test.dart';
import 'package:test_lab/booking.dart';

void main() {
  test('unit: boş kontenjan kabul edilir', () {
    expect(canReserve(0, 1), isTrue);
  });
  test('unit: dolu ve geçersiz kontenjan reddedilir', () {
    expect(canReserve(1, 1), isFalse);
    expect(canReserve(-1, 1), isFalse);
    expect(canReserve(0, 0), isFalse);
  });
}
