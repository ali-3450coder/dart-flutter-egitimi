import 'resource.dart';

void main() {
  // 14 temel UTF-16 birimi + 26 boşluk = 40.
  final actual = selectResource('{"id":"rules"}${' '.padRight(26)}');
  if (actual != 'Kullanım kuralları') {
    print('Kayıtlı kaynak dönmedi.');
    return;
  }
  print('RESOURCE_SELECTED');
}
