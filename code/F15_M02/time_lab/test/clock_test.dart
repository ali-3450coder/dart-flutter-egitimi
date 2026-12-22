import 'package:flutter_test/flutter_test.dart';
import 'package:time_lab/lease.dart';

void main() {
  test('clock: tam deadline anında geçersiz; sistem saatine bağlı değil', () {
    final deadline = DateTime.utc(2030, 1, 1, 12);
    var current = deadline.subtract(const Duration(milliseconds: 1));
    final lease = Lease(deadline, now: () => current);
    expect(lease.valid, isTrue);
    current = deadline;
    expect(lease.valid, isFalse);
    current = deadline.add(const Duration(days: 1));
    expect(lease.valid, isFalse);
  });
}
