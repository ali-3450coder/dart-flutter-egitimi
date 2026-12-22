import 'outcome.dart';

void main() {
  print('temiz: ${outcomeExit(accepted: 2, rejected: 0, fatal: false)}');
  print('kısmi: ${outcomeExit(accepted: 2, rejected: 1, fatal: false)}');
  print('ölümcül: ${outcomeExit(accepted: 2, rejected: 1, fatal: true)}');
}
