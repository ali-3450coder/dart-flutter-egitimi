class WalletFixture {
  WalletFixture(this.alias, this.address, this._privateFixture);

  final String alias;
  final String address;
  final String _privateFixture;

  Map<String, String> publicRecord() {
    return {'alias': alias, 'address': address};
  }

  bool hasLocalFixture() => _privateFixture.isNotEmpty;
}

void main() {
  final wallet = WalletFixture('deneme', 'yerel-adres', 'saha-degeri');
  print(wallet.publicRecord());
  print('Yerel veri hazır: ${wallet.hasLocalFixture()}');
}
