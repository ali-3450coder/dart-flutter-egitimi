import 'package:asset_lab/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('bağımsız metin kaynağı paketlenir', () async {
    expect(await readMessage(), 'Merhaba Öğrenci, kaynak pakette! 🧭\n');
  });
}
