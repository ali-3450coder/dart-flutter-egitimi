import 'dart:io';

import 'wallet.dart';

bool rejectsAddress(Map<String, String> stored) {
  try {
    publicWallet(stored);
    return false;
  } on ArgumentError {
    return true;
  }
}

void main() {
  final stored = {'address': 'yerel-b', 'secret': 'sentetik'};
  final wallet = publicWallet(stored);
  if (wallet.length != 1 ||
      wallet['address'] != 'yerel-b' ||
      stored.length != 2 ||
      stored['address'] != 'yerel-b' ||
      stored['secret'] != 'sentetik' ||
      !rejectsAddress({}) ||
      !rejectsAddress({'address': ''})) {
    print('Açık kayıt kontrolü başarısız.');
    exitCode = 1;
    return;
  }
  print('Açık kayıt kontrolü geçti.');
}
