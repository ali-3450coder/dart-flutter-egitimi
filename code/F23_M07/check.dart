import 'main.dart';

void main() {
  if (!canApprove('a', 'a', true) ||
      canApprove('a', 'a', false) ||
      canApprove('a', 'b', true) ||
      canApprove('', '', true)) {
    throw StateError('Onay sınırı uyuşmadı.');
  }
  print('Onay sınırı doğrulandı.');
}
