import 'dart:convert';
import 'dart:io';

import 'proxy.dart';

void check(bool condition, String label) {
  if (!condition) throw StateError(label);
}

Future<void> main() async {
  check(Fixture.mayRead('alice', 'alice'), 'owner denied');
  check(!Fixture.mayRead('alice', 'bob'), 'foreign_owner');
  var clock = 0;
  final fixture = await Fixture.start(() => clock);
  final client = HttpClient();
  Future<(int, String, String?)> send({
    String path = '/reports/alice',
    String method = 'GET',
    bool authenticated = true,
    bool query = false,
    String? overrideKey,
    bool overrideUrl = false,
    int bodySize = 0,
  }) async {
    var uri = fixture.uri(path);
    if (query) uri = uri.replace(query: 'url=http://untrusted.invalid');
    final request = await client
        .openUrl(method, uri)
        .timeout(const Duration(seconds: 5));
    if (authenticated)
      request.headers.set('Authorization', 'Bearer $fixtureCaller');
    if (overrideKey != null) request.headers.set('X-Api-Key', overrideKey);
    if (overrideUrl)
      request.headers.set('X-Upstream-Url', 'http://untrusted.invalid');
    if (bodySize > 0) {
      request.contentLength = bodySize;
      request.add(List<int>.filled(bodySize, 97));
    }
    final response = await request.close().timeout(const Duration(seconds: 5));
    final body = utf8.decode(
      await bounded(response, 256).timeout(const Duration(seconds: 5)),
    );
    return (response.statusCode, body, response.headers.value('X-Private-Key'));
  }

  try {
    check((await send(authenticated: false)).$1 == 401, 'caller_auth');
    check((await send(path: '/reports/bob')).$1 == 403, 'ownership');
    check((await send(query: true)).$1 == 400, 'arbitrary_target');
    check(
      (await send(overrideKey: 'client-controlled')).$1 == 400,
      'key_override',
    );
    check((await send(overrideUrl: true)).$1 == 400, 'url_header');
    check((await send(path: '/unknown')).$1 == 404, 'unknown_route');
    check((await send(method: 'POST')).$1 == 405, 'method');
    check((await send(bodySize: 33)).$1 == 413, 'body_limit');
    check(fixture.vendorHits == 0, 'rejected_request_reached_vendor');
    print(
      'PASS: caller ownership route query method key and request bound enforced',
    );
    final own = await send();
    check(
      own.$1 == 200 && own.$2 == 'çay raporu' && own.$3 == null,
      'safe_report',
    );
    check(!own.$2.contains(fixtureCredential), 'credential_in_response');
    check(
      fixture.vendorValid && fixture.vendorHits == 1,
      'server_owned_upstream',
    );
    print(
      'PASS: fixed upstream server credential UTF8 field allowlist no private header',
    );
    fixture.vendorMode = 500;
    final failed = await send();
    check(failed.$1 == 502 && failed.$2 == 'upstream_failed', 'safe_error');
    check((await send()).$1 == 429 && fixture.vendorHits == 2, 'rate_limit');
    clock = 10;
    fixture.vendorMode = 302;
    final redirected = await send();
    check(
      redirected.$1 == 502 && fixture.vendorHits == 3 && fixture.vendorValid,
      'redirect_followed',
    );
    fixture.vendorMode = 200;
    check((await send()).$1 == 200, 'window_reset');
    check((await send()).$1 == 429 && fixture.vendorHits == 4, 'reset_limit');
    clock = 20;
    fixture.vendorOversize = true;
    check(
      (await send()).$1 == 502 && fixture.vendorHits == 5,
      'response_limit',
    );
    fixture.vendorOversize = false;
    check(
      (await send()).$1 == 200 && fixture.vendorHits == 6,
      'response_recovery',
    );
    check(
      fixture.logs.every((line) => RegExp(r'^status=[0-9]{3}$').hasMatch(line)),
      'unsafe_log',
    );
    print(
      'PASS: sanitized error bounded quota reset and upstream redirects disabled',
    );
  } finally {
    client.close(force: true);
    await fixture.dispose();
  }
  print('PASS: both loopback servers handlers and clients cleaned');
}
