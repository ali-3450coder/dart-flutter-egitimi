import 'dart:convert';
import 'dart:io';

import 'fixture.dart';
import 'sessions.dart';

void check(bool condition, String label) {
  if (!condition) throw StateError(label);
}

Future<void> main() async {
  var clock = 0;
  final sessions = Sessions(() => clock);
  const alice = Principal('alice');
  final first = sessions.establish(alice);
  check(sessions.authenticate(first.access) != null, 'new_access');
  check(sessions.mayRead(alice, 'alice'), 'owner denied');
  check(!sessions.mayRead(alice, 'bob'), 'foreign_owner');
  clock = 10;
  check(sessions.authenticate(first.access) == null, 'expiry_boundary');
  final second = sessions.rotate(first.refresh);
  check(second != null && second.access != first.access, 'rotation');
  check(sessions.authenticate(second!.access) != null, 'rotated_access');
  check(sessions.rotate(first.refresh) == null, 'reuse');
  check(sessions.authenticate(second.access) == null, 'family_access');
  check(sessions.rotate(second.refresh) == null, 'family_refresh');
  final expiring = sessions.establish(alice);
  clock = 110;
  check(sessions.rotate(expiring.refresh) == null, 'refresh_expiry');
  print('PASS: owner policy expiry boundary rotation reuse family revocation');

  final fixture = await Fixture.start(sessions);
  final client = HttpClient();
  Future<(int, String, String?)> send(
    String method,
    String path, [
    String? token,
  ]) async {
    final request = await client
        .openUrl(method, fixture.uri(path))
        .timeout(const Duration(seconds: 5));
    if (token != null) request.headers.set('Authorization', 'Bearer $token');
    final response = await request.close().timeout(const Duration(seconds: 5));
    final body = await response
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 5));
    return (
      response.statusCode,
      body,
      response.headers.value('WWW-Authenticate'),
    );
  }

  try {
    final missing = await send('GET', '/notes/alice');
    check(
      missing.$1 == 401 && missing.$3 == 'Bearer realm="fixture"',
      'missing',
    );
    final invalid = await send('GET', '/notes/alice', 'unknown');
    check(
      invalid.$1 == 401 && invalid.$3!.contains('invalid_token'),
      'invalid',
    );
    final pair = sessions.establish(alice);
    final own = await send('GET', '/notes/alice', pair.access);
    check(own.$1 == 200 && own.$2 == 'çay notu', 'own_http');
    check(
      (await send('GET', '/notes/bob', pair.access)).$1 == 403,
      'foreign_http',
    );
    final admin = sessions.establish(const Principal('auditor', admin: true));
    check((await send('GET', '/notes/bob', admin.access)).$1 == 200, 'admin');
    check(
      (await send('GET', '/notes/alice', pair.refresh)).$1 == 401,
      'token_kind',
    );
    clock += 10;
    check(
      (await send('GET', '/notes/alice', pair.access)).$1 == 401,
      'expired_http',
    );
    print(
      'PASS: real HTTP missing invalid 401 owner 200 foreign 403 admin UTF8 expiry',
    );
    final renewed = await send('POST', '/refresh', pair.refresh);
    check(renewed.$1 == 200, 'refresh_http');
    final values = renewed.$2.split('\n');
    check(values.length == 2, 'pair_shape');
    check(
      (await send('GET', '/notes/alice', values[0])).$1 == 200,
      'renewed_http',
    );
    check(
      (await send('POST', '/refresh', pair.refresh)).$1 == 401,
      'replay_http',
    );
    check(
      (await send('GET', '/notes/alice', values[0])).$1 == 401,
      'revoked_http',
    );
    check(
      (await send('POST', '/refresh', values[1])).$1 == 401,
      'revoked_refresh_http',
    );
    print(
      'PASS: real HTTP rotation replay denies descendant access and refresh',
    );
    final logout = sessions.establish(alice);
    check((await send('POST', '/logout', logout.access)).$1 == 204, 'logout');
    check(
      (await send('GET', '/notes/alice', logout.access)).$1 == 401,
      'logout_access',
    );
    check(
      (await send('POST', '/refresh', logout.refresh)).$1 == 401,
      'logout_refresh',
    );
    print('PASS: real HTTP logout revokes session access and refresh');
  } finally {
    client.close(force: true);
    await fixture.dispose();
  }
  print('PASS: client server handlers cleaned without token logging');
}
