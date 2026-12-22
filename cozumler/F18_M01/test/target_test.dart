import 'package:flutter_test/flutter_test.dart';
import 'package:renderer_lab/main.dart';

void main() {
  test('yerel ve JavaScript etiketleri', () {
    expect(targetLabel(isWeb: false, isWasm: false), 'Dart: yerel');
    expect(targetLabel(isWeb: true, isWasm: false), 'Dart: JavaScript');
  });

  test('Wasm webde ayri etiket alir', () {
    expect(targetLabel(isWeb: true, isWasm: true), 'Dart: Wasm');
  });
}
