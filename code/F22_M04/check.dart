import 'main.dart';

void expectRejection(String body) {
  try {
    parseDraft(body);
  } on FormatException {
    return;
  }
  throw StateError('Reddedilmesi gereken belge kabul edildi.');
}

void main() {
  final draft = parseDraft('{"title":" Özgeçmiş ","pages":20}');
  if (draft.title != 'Özgeçmiş' || draft.pages != 20) {
    throw StateError('Geçerli taslak doğru aktarılmadı.');
  }
  expectRejection('{');
  expectRejection('[]');
  expectRejection('{"title":"a"}');
  expectRejection('{"title":"a","pages":"3"}');
  expectRejection('{"title":"a","pages":3.0}');
  expectRejection('{"title":"a","pages":0}');
  expectRejection('{"title":"a","pages":21}');
  expectRejection('{"title":" ","pages":3}');
  expectRejection('{"title":"a","pages":3,"publish":true}');
  print('Şema ve iş kuralı denetlendi.');
}
