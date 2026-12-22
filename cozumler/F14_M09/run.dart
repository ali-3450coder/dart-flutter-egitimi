import 'dart:async';

import 'cache.dart';
import 'fixture.dart';

void check(bool condition, String label) {
  if (!condition) throw StateError(label);
}

Future<void> fails(Future<View> work, String reason) async {
  try {
    await work;
  } on CacheFailure catch (error) {
    check(error.reason == reason, 'wrong_failure');
    return;
  }
  throw StateError('expected_$reason');
}

Future<void> main() async {
  var clock = 0;
  final fixture = await Fixture.start();
  final endpoint = fixture.uri;
  final cache = AppCache(endpoint, () => clock)
    ..session('alice', 'fixture-alice');
  final blocked = AppCache(endpoint, () => clock)
    ..session('alice', 'fixture-alice');
  var disposed = false;
  try {
    check((await cache.read()).data == 'çay alice v1', 'first_200');
    check(
      (await cache.read()).source == 'fresh' && fixture.hits == 1,
      'fresh_hit',
    );
    clock = 10;
    final validated = await cache.read();
    check(
      validated.data == 'çay alice v1' && validated.source == 'validated',
      'reuse_304',
    );
    check(fixture.conditions.last == '"alice-v1"', 'if_none_match');
    fixture.version = 2;
    clock = 20;
    check((await cache.read()).data == 'çay alice v2', 'changed_200');
    print(
      'PASS: real HTTP 200 fresh hit ETag If-None-Match 304 body reuse changed 200',
    );
    fixture.policy = 'private, no-cache';
    clock = 30;
    await cache.read();
    final before = fixture.hits;
    check(
      (await cache.read()).source == 'validated' && fixture.hits == before + 1,
      'no_cache_revalidation',
    );
    await blocked.read();
    fixture.policy = 'no-store';
    await cache.read();
    check(cache.entries.isEmpty, 'no_store');
    fixture.mode = 304;
    await fails(cache.read(), '304_without_entry');
    fixture.mode = 200;
    fixture.policy = 'private, max-age=10';
    for (final status in [401, 403, 500]) {
      cache.session('alice', 'fixture-alice');
      fixture.mode = 200;
      await cache.read();
      clock += 10;
      fixture.mode = status;
      final generation = cache.generation;
      final snapshot = cache.entries.values.single;
      final gate = fixture.errorHold = Completer<void>();
      try {
        await fails(
          cache.read(),
          'http_$status',
        ).timeout(const Duration(seconds: 5));
        check(!gate.isCompleted, 'error_body_waited');
      } finally {
        gate.complete();
        fixture.errorHold = null;
      }
      if (status == 500) {
        check(cache.generation == generation, 'server_error_generation');
      } else {
        check(cache.entries.isEmpty, 'auth_invalidation');
        check(cache.generation == generation + 1, 'auth_generation');
        try {
          cache.ensureCurrent(generation);
          throw StateError('obsolete_generation_accepted');
        } on CacheFailure catch (error) {
          check(error.reason == 'session_changed', 'generation_failure');
        }
        cache.ensureCurrent(cache.generation);
        await fails(
          Future<View>.sync(() => cache.offline(snapshot, generation)),
          'session_changed',
        );
      }
    }
    print(
      'PASS: no-cache revalidates no-store removes 304 miss and 401 403 500 never stale',
    );
    fixture.mode = 200;
    cache.session('alice', 'fixture-alice');
    await cache.read();
    clock += 10;
    fixture.hold = Completer<void>();
    final pending = cache.read();
    await fixture.entered.future.timeout(const Duration(seconds: 5));
    cache.session('bob', 'fixture-bob');
    fixture.hold!.complete();
    await fails(pending, 'session_changed');
    check(cache.entries.isEmpty, 'old_response_cached');
    await fixture.released.future.timeout(const Duration(seconds: 5));
    check((await cache.read()).data == 'çay bob v2', 'account_partition');
    cache.session(null, null);
    check(cache.entries.isEmpty, 'logout_clear');
    await fails(cache.read(), 'signed_out');
    cache.session('bob', 'fixture-bob');
    fixture.large = true;
    var limited = false;
    try {
      await cache.read();
    } on FormatException {
      limited = true;
    }
    check(limited && cache.entries.isEmpty, 'response_limit');
    fixture.large = false;
    await cache.read();
    print(
      'PASS: session switch rejects in-flight old response logout clears and 257 byte limit',
    );
    await fixture.dispose();
    disposed = true;
    clock += 10;
    final offline = await cache.read();
    check(
      offline.stale &&
          offline.source == 'offline' &&
          offline.data == 'çay bob v2',
      'offline_label',
    );
    await fails(blocked.read(), 'offline_unavailable');
    print('STALE: çay bob v2 (offline)');
    clock += 21;
    await fails(cache.read(), 'offline_unavailable');
    print(
      'PASS: actual loopback outage bounded labelled stale no-cache denied age limit',
    );
  } finally {
    if (!disposed) await fixture.dispose();
  }
  print('PASS: finite HTTP handlers server and per-request clients cleaned');
}
