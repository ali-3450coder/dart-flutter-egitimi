import 'main.dart';

void main() {
  const internal = 'saha-gizli';
  final wallet = WalletFixture('a', 'yerel-a', internal);
  final public = wallet.publicRecord();
  public['alias'] = 'değişti';
  if (wallet.publicRecord()['alias'] != 'a' ||
      wallet.publicRecord()['address'] != 'yerel-a' ||
      wallet.publicRecord().length != 2 ||
      wallet.publicRecord().values.contains(internal) ||
      !wallet.hasLocalFixture() ||
      WalletFixture('b', 'yerel-b', '').hasLocalFixture()) {
    throw StateError('Saklama sınırı uyuşmadı.');
  }
  print('Saklama sınırı doğrulandı.');
}
