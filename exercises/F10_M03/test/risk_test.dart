import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('aynı eksende üç zorunluluk reddedilir ve onarılır', () {
    expect(
      () => Positioned(left: 0, right: 0, width: 40, child: const SizedBox()),
      throwsAssertionError,
    );
    const repaired = Positioned(
      left: 0,
      right: 0,
      height: 40,
      child: SizedBox(),
    );
    expect(repaired.width, isNull);
  });
}
