import 'main.dart' as chainlens;

void main() {
  if (!chainlens.allowDisplay('a', 'a', true) ||
      chainlens.allowDisplay('b', 'a', true) ||
      chainlens.allowDisplay('a', 'a', false)) {
    throw StateError('Paket okuma kuralı uyuşmadı.');
  }
  print('Paket okuma kuralı doğrulandı.');
}
