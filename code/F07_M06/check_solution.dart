import '../../cozumler/F07_M06/main.dart' as solution;

void main() {
  if (solution.label(7) != 'value=7' ||
      solution.label(7, prefix: 'sayı') != 'sayı=7') {
    throw StateError('eski/yeni çağrı sözleşmesi bozuldu');
  }
  print('küçük uygulama: eski/yeni çağrı doğrulandı');
}
