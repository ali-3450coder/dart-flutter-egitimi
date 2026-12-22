import 'dart:io';

import 'budget.dart';

bool rejectsNegative(int input, int output) {
  try {
    estimateCost(input, output);
    return false;
  } on ArgumentError {
    return true;
  }
}

void main() {
  if (estimateCost(2, 3) != 19 ||
      estimateCost(0, 0) != 0 ||
      estimateCost(0, 2) != 10 ||
      estimateCost(2, 0) != 4 ||
      !rejectsNegative(-1, 1) ||
      !rejectsNegative(1, -1)) {
    print('Maliyet kontrolü başarısız.');
    exitCode = 1;
    return;
  }
  print('Maliyet kontrolü geçti.');
}
