import 'package:flutter_test/flutter_test.dart';
import 'package:history_lab/main.dart';

void main() {
  test('rota URI yolu ekrani secer', () {
    expect(screenTitle(Uri.parse('/')), 'Ders listesi');
    expect(screenTitle(Uri.parse('/ders/42?sekme=notlar')), 'Ders 42');
    expect(screenTitle(Uri.parse('/ders/99')), 'Sayfa bulunamadi');
  });

  test('yardim derin baglantisi ekrani acar', () {
    expect(screenTitle(Uri.parse('/yardim')), 'Yardim');
  });
}
