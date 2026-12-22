import 'dart:io';

import 'portfolio.dart';

void main() {
  final portfolio = readPortfolio(
    File('fixture.json').readAsStringSync(),
    'demo-a',
    7,
  );
  print('Bakiye: ${portfolio.balance}');
  print('İşlem: ${portfolio.txId} / ${portfolio.amount}');
}
