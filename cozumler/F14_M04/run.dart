import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'policy.dart';
import 'transport.dart';

void check(bool value, String label) {
  if (!value) throw StateError(label);
}

Future<void> issue(Future<Object?> Function() action, String code) async {
  try {
    await action();
    throw StateError('invalid policy accepted');
  } on PolicyIssue catch (error) {
    check(error.code == code, 'policy issue code');
  }
}

Future<void> policyTests() async {
  final now = DateTime.utc(2026, 11, 5);
  check(retryDelay('2', now) == 2000, 'seconds Retry-After');
  check(
    retryDelay(HttpDate.format(now.add(const Duration(seconds: 3))), now) ==
        3000,
    'date Retry-After',
  );
  check(
    retryDelay(
          HttpDate.format(now.subtract(const Duration(seconds: 3))),
          now,
        ) ==
        0,
    'past Retry-After',
  );
  for (final bad in [
    null,
    '-1',
    'SECRET',
    '6',
    '999999999999999999999999999',
    HttpDate.format(now.add(const Duration(seconds: 6))),
  ]) {
    check(retryDelay(bad, now) == null, 'invalid Retry-After');
  }
  var clock = 0;
  final waits = <int>[];
  final starts = <int>[];
  var calls = 0;
  Future<PageReply> fetch(int remaining) async {
    check(remaining > 0, 'remaining budget');
    starts.add(clock);
    calls++;
    return PageReply(calls < 3 ? 503 : 200, null);
  }

  final result = await retryGet(
    method: 'GET',
    fetch: fetch,
    elapsedMs: () => clock,
    utcNow: () => now,
    wait: (ms) async {
      waits.add(ms);
      clock += ms;
    },
  );
  check(
    result.status == 200 &&
        calls == 3 &&
        waits.join(',') == '100,200' &&
        starts.join(',') == '0,100,300',
    'bounded backoff',
  );
  calls = 0;
  await retryGet(
    method: 'GET',
    fetch: (_) async {
      calls++;
      return const PageReply(503, null);
    },
    elapsedMs: () => 0,
    utcNow: () => now,
    wait: (_) async {},
  );
  check(calls == 3, 'max attempts');
  calls = 0;
  await issue(
    () => retryGet(
      method: 'POST',
      fetch: (_) async {
        calls++;
        return const PageReply(200, null);
      },
      elapsedMs: () => 0,
      utcNow: () => now,
      wait: (_) async {},
    ),
    'get_only',
  );
  check(calls == 0, 'POST never sent');
  for (final reply in [
    const PageReply(400, null),
    const PageReply(429, null, 'SECRET'),
  ]) {
    calls = 0;
    await retryGet(
      method: 'GET',
      fetch: (_) async {
        calls++;
        return reply;
      },
      elapsedMs: () => 0,
      utcNow: () => now,
      wait: (_) async {},
    );
    check(calls == 1, 'no unsafe retry');
  }
  await issue(
    () => retryGet(
      method: 'GET',
      fetch: (_) async => const PageReply(429, null, '2'),
      elapsedMs: () => 0,
      utcNow: () => now,
      wait: (_) async {},
      budgetMs: 1000,
    ),
    'budget',
  );
  clock = 0;
  await issue(
    () => retryGet(
      method: 'GET',
      fetch: (_) async {
        clock = 1000;
        return const PageReply(200, null);
      },
      elapsedMs: () => clock,
      utcNow: () => now,
      wait: (_) async {},
      budgetMs: 1000,
    ),
    'budget',
  );
  print(
    'PASS: retry GET only maxAttempts backoff budget seconds dates no unsafe retry',
  );
  final first = Uri.parse('http://127.0.0.1:8000/pages');
  for (final bad in [
    'https://evil.invalid/pages?cursor=b',
    'http://127.0.0.1:8001/pages?cursor=b',
    '/other?cursor=b',
    '?cursor=b&cursor=b',
    '?cursor=SECRET!',
    '?cursor=b#',
    '?cursor=b&x=1',
    '?',
    '?cursor=',
    'http://user@127.0.0.1:8000/pages?cursor=b',
  ]) {
    await issue(() async => checkedNext(first, bad), 'next');
  }
  final ids = await collectPages(
    first,
    (uri) async => PageReply(200, {
      'items': [uri.hasQuery ? 2 : 1],
      'next': uri.hasQuery ? null : '?cursor=b',
    }),
  );
  check(ids.join(',') == '1,2', 'page order');
  try {
    ids.add(3);
    throw StateError('mutable page result');
  } on UnsupportedError {
    // Beklenen: yalnız tamamlanmış immutable sonuç yayımlanır.
  }
  await issue(
    () => collectPages(
      first,
      (_) async => const PageReply(200, {'items': [], 'next': '?cursor=b'}),
    ),
    'page_loop',
  );
  await issue(
    () => collectPages(
      first,
      (_) async => const PageReply(200, {
        'items': [1],
        'next': '?cursor=b',
      }),
    ),
    'duplicate',
  );
  await issue(
    () => collectPages(
      first,
      (_) async => const PageReply(200, {'items': [], 'next': '?cursor=b'}),
      maxPages: 1,
    ),
    'max_pages',
  );
  await issue(
    () => collectPages(
      first,
      (_) async => const PageReply(200, {
        'items': [1],
        'next': 3,
      }),
    ),
    'next',
  );
  await issue(
    () => collectPages(
      first,
      (_) async => const PageReply(200, {
        'items': ['SECRET'],
        'next': null,
      }),
    ),
    'item',
  );
  await issue(
    () => collectPages(
      first,
      (_) async => const PageReply(200, {
        'items': [1, 2, 3],
        'next': null,
      }),
    ),
    'items',
  );
  await issue(
    () => collectPages(
      first,
      (_) async => const PageReply(500, {'items': [], 'next': null}),
    ),
    'page_shape',
  );
  print(
    'PASS: pagination same origin path cursor loop maxPages duplicates shape',
  );
}

Future<void> networkTests() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final port = server.port;
  final entered = {
    for (final path in ['/observe', '/abort', '/body']) path: Completer<void>(),
  };
  final release = {for (final path in entered.keys) path: Completer<void>()};
  final pending = <Future<void>>{};
  final failures = <Object>[];
  var commits = 0;
  var limited = 0;
  Future<void> serve(HttpRequest request) async {
    await request.drain<void>();
    final path = request.uri.path;
    if (entered.containsKey(path)) {
      commits++;
      entered[path]!.complete();
      if (path == '/body') {
        request.response.bufferOutput = false;
        request.response.write('a');
        await request.response.flush();
      }
      await release[path]!.future;
      request.response.write('late');
      await request.response.close();
      return;
    }
    request.response.headers.contentType = ContentType.json;
    Object body = {'ok': true};
    if (path == '/limited' && limited++ == 0) {
      request.response.statusCode = 429;
      request.response.headers.set('retry-after', '0');
    }
    if (path == '/pages') {
      body = {
        'items': [request.uri.hasQuery ? 2 : 1],
        'next': request.uri.hasQuery ? null : '?cursor=b',
      };
    }
    request.response.add(utf8.encode(jsonEncode(body)));
    await request.response.close();
  }

  final subscription = server.listen((request) {
    late Future<void> task;
    task = serve(request)
        .catchError((Object error) {
          failures.add(error);
        })
        .whenComplete(() => pending.remove(task));
    pending.add(task);
  });
  final client = HttpClient()..findProxy = (_) => 'DIRECT';
  Uri uri(String path) => Uri.http('127.0.0.1:$port', path);
  Future<Object?> outcome(Future<Wire> result) async {
    try {
      await result;
      return null;
    } catch (error) {
      return error;
    }
  }

  try {
    await (() async {
      final observed = await RequestTask.start(client, uri('/observe'));
      await entered['/observe']!.future;
      try {
        await observed.result.timeout(Duration.zero);
        throw StateError('observation did not timeout');
      } on TimeoutException {
        check(!observed.cancelled, 'timeout unexpectedly cancelled');
      }
      release['/observe']!.complete();
      check(
        utf8.decode((await observed.result).bytes) == 'late',
        'late observation result',
      );
      final aborted = await RequestTask.start(client, uri('/abort'));
      final abortedResult = outcome(aborted.result);
      await entered['/abort']!.future;
      try {
        await aborted.result.timeout(
          Duration.zero,
          onTimeout: () {
            unawaited(aborted.cancel());
            throw TimeoutException('request deadline');
          },
        );
      } on TimeoutException {
        await aborted.cancel();
      }
      check(await abortedResult is Cancelled, 'request abort before headers');
      release['/abort']!.complete();
      final body = await RequestTask.start(client, uri('/body'));
      final bodyResult = outcome(body.result);
      await body.headers.future;
      await body.firstChunk.future;
      await body.cancel();
      check(await bodyResult is Cancelled, 'body subscription cancel');
      release['/body']!.complete();
      check(commits == 3, 'cancel is not server rollback');
      final fast = await RequestTask.start(client, uri('/fast'));
      check(
        (await fast.result).status == 200,
        'unrelated request remains usable',
      );
      print(
        'PASS: real observation late result deadline request abort body cancel independent client',
      );
      var fakeClock = 0;
      final waits = <int>[];
      Future<PageReply> fetchUri(Uri target) async {
        final task = await RequestTask.start(client, target);
        final wire = await task.result;
        return PageReply(
          wire.status,
          jsonDecode(utf8.decode(wire.bytes)),
          wire.retryAfter,
        );
      }

      final reply = await retryGet(
        method: 'GET',
        fetch: (_) => fetchUri(uri('/limited')),
        elapsedMs: () => fakeClock,
        utcNow: () => DateTime.utc(2026, 11, 5),
        wait: (ms) async {
          waits.add(ms);
          fakeClock += ms;
        },
      );
      check(
        reply.status == 200 && limited == 2 && waits.single == 100,
        'real 429 bounded retry',
      );
      final pages = await collectPages(uri('/pages'), fetchUri);
      check(pages.join(',') == '1,2', 'real pages');
      print('PASS: real server429 Retry-After GET retry and two cursor pages');
    })().timeout(const Duration(seconds: 20));
  } finally {
    for (final gate in release.values) {
      if (!gate.isCompleted) gate.complete();
    }
    client.close(force: true);
    await server.close(force: true);
    await subscription.cancel();
    await Future.wait(pending.toList());
  }
  check(failures.isEmpty, 'server handler failure');
  print('PASS: all gates released handlers observed resources cleaned');
}

Future<void> main() async {
  await policyTests();
  await networkTests();
}
