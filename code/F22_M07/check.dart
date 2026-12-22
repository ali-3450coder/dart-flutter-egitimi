import 'main.dart';

void main() {
  const fixtureSecret = 'sentetik-sir';
  var calls = 0;
  final proxy = ModelProxy(fixtureSecret, (prompt, secret) {
    calls++;
    if (secret != fixtureSecret) throw StateError('Yanlış saha girdisi.');
    if (prompt == 'hata') throw StateError('İç ayrıntı: $secret');
    if (prompt == 'yansıma') return 'İç ayrıntı: $secret';
    return 'Yanıt: $prompt';
  });
  final denied = proxy.reply(authenticated: false, prompt: 'metin');
  final empty = proxy.reply(authenticated: true, prompt: ' ');
  if (calls != 0 ||
      denied != 'İstek reddedildi.' ||
      empty != 'İstem gerekli.') {
    throw StateError('Erken ret çalışmadı.');
  }
  final ok = proxy.reply(authenticated: true, prompt: 'metin');
  final failure = proxy.reply(authenticated: true, prompt: 'hata');
  final echo = proxy.reply(authenticated: true, prompt: 'yansıma');
  if (calls != 3 ||
      ok != 'Yanıt: metin' ||
      failure != 'Yanıt kullanılamıyor.' ||
      echo != failure ||
      [ok, failure, echo].any((text) => text.contains(fixtureSecret))) {
    throw StateError('Sağlayıcı sonucu yanlış aktarıldı.');
  }
  print('Çağrı sınırı ve sır denetimi doğrulandı.');
}
