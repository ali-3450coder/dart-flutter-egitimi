import 'flow.dart';

void check(bool condition, String label) {
  if (!condition) throw StateError(label);
}

void main() {
  const client = 'native-demo';
  const redirect = 'com.example.lesson:/callback';
  final pending = PendingLogin(redirect, 'fixture-state');
  check(!pending.acceptCallback(redirect, 'foreign-state'), 'foreign_state');
  check(
    !pending.acceptCallback('$redirect/extra', 'fixture-state'),
    'foreign_redirect',
  );
  check(pending.acceptCallback(redirect, 'fixture-state'), 'callback denied');
  check(!pending.acceptCallback(redirect, 'fixture-state'), 'callback_replay');
  print('PASS: callback exact redirect state binding and single consumption');

  var clock = 0;
  final model = CodeModel(() => clock);
  check(
    model.authorize(client, '$redirect/extra', rfcChallenge, 'S256') == null,
    'registration',
  );
  check(
    model.authorize(client, redirect, rfcChallenge, 'plain') == null,
    'downgrade',
  );
  final code = model.authorize(client, redirect, rfcChallenge, 'S256');
  check(code != null, 'grant_missing');
  check(
    !model.exchangeFixture(code!, client, redirect, 'intercepted-no-verifier'),
    'interception',
  );
  check(
    !model.exchangeFixture(code, 'other-client', redirect, rfcVerifier),
    'client_binding',
  );
  check(
    !model.exchangeFixture(code, client, '$redirect/extra', rfcVerifier),
    'redirect_binding',
  );
  check(model.exchangeFixture(code, client, redirect, rfcVerifier), 'exchange');
  check(
    !model.exchangeFixture(code, client, redirect, rfcVerifier),
    'code_replay',
  );
  print(
    'PASS: RFC vector fixture interception client redirect binding and code replay',
  );

  final expiring = model.authorize(client, redirect, rfcChallenge, 'S256');
  clock = 30;
  check(
    !model.exchangeFixture(expiring!, client, redirect, rfcVerifier),
    'code_expiry',
  );
  check(
    !model.exchangeFixture('unknown', client, redirect, rfcVerifier),
    'unknown_code',
  );
  print('PASS: code expiry boundary unknown code and S256-only model');
  print(
    'SCOPE: no browser HTTP SHA256 JWT signature or mobile redirect execution',
  );
}
