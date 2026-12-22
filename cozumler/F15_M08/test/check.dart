import 'dart:io';

import '../lib/reservation.dart';

void check(String name, bool condition) {
  if (condition) {
    print('PASS $name');
  } else {
    stderr.writeln('FAIL $name');
    exitCode = 1;
  }
}

void main() {
  check('available_slot', canReserve(1, 0));
  check('full_capacity_rejected', !canReserve(1, 1));
  check('invalid_capacity_rejected', !canReserve(0, 0));
  check('invalid_count_rejected', !canReserve(1, -1));
}
