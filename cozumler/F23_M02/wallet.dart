Map<String, String> publicWallet(Map<String, String> stored) {
  final address = stored['address'];
  if (address == null || address.isEmpty) {
    throw ArgumentError('Adres gerekli.');
  }
  return {'address': address};
}
