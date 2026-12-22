// RFC7636 Appendix B: yalnız tek sabit vektör, SHA256 uygulaması değil.
const rfcVerifier = 'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk';
const rfcChallenge = 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM';

String? fixtureChallenge(String verifier) =>
    verifier == rfcVerifier ? rfcChallenge : null;

class PendingLogin {
  final String redirect;
  final String state;
  bool consumed = false;
  PendingLogin(this.redirect, this.state);

  bool acceptCallback(String receivedRedirect, String receivedState) {
    if (consumed || receivedRedirect != redirect || receivedState != state) {
      return false;
    }
    // Başlangıç: belirsizlikte reddet, doğru callback de henüz kabul edilmez.
    return false;
  }
}

class CodeGrant {
  final String client;
  final String redirect;
  final String challenge;
  final int expires;
  bool used = false;
  CodeGrant(this.client, this.redirect, this.challenge, this.expires);
}

class CodeModel {
  final int Function() now;
  final codes = <String, CodeGrant>{};
  final registered = <String, String>{
    'native-demo': 'com.example.lesson:/callback',
  };
  int serial = 0;
  CodeModel(this.now);

  // Kullanıcı onayı fixture önkoşuludur; gerçek /authorize endpoint'i değil.
  String? authorize(
    String client,
    String redirect,
    String challenge,
    String method,
  ) {
    if (registered[client] != redirect ||
        method != 'S256' ||
        challenge != rfcChallenge)
      return null;
    final code = 'fixture-code-${++serial}';
    codes[code] = CodeGrant(client, redirect, challenge, now() + 30);
    return code;
  }

  bool exchangeFixture(
    String code,
    String client,
    String redirect,
    String verifier,
  ) {
    final grant = codes[code];
    if (grant == null ||
        grant.used ||
        now() >= grant.expires ||
        grant.client != client ||
        grant.redirect != redirect)
      return false;
    final calculated = fixtureChallenge(verifier);
    if (calculated == null || calculated != grant.challenge) return false;
    grant.used = true;
    return true;
  }
}
