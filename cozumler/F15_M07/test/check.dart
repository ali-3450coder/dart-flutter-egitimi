import 'dart:async';
import 'dart:convert';

import '../lib/product_log.dart';

void check(bool condition, String name) {
  if (!condition) throw StateError(name);
}

// toString yan etki üretirse veya çağrılırsa test bunu yakalar.
class HostileError implements Exception {
  int reads = 0;
  @override
  String toString() {
    reads++;
    throw StateError('hostile_to_string');
  }
}

void main() {
  final normal = ProductLog();
  check(
    normal.reportFailure(TimeoutException('fixture_secret'), 1000),
    'record',
  );
  final event = jsonDecode(normal.lines.single) as Map<String, dynamic>;
  check(event.length == 4, 'output_schema');
  check(event['event'] == 'save_failed', 'event');
  check(event['code'] == 'timeout', 'code');
  check(event['correlationId'] == 'op-1', 'internal_id');
  check(event['latencyBucket'] == 'slow', 'bucket_boundary');
  check(!normal.lines.single.contains('fixture_secret'), 'no_raw_exception');
  final boundary = ProductLog();
  check(
    boundary.recordFailure({'code': 'timeout', 'latencyMs': 999}),
    'latency_999',
  );
  check(
    boundary.recordFailure({'code': 'timeout', 'latencyMs': 60000}),
    'latency_60000',
  );
  check(
    (jsonDecode(boundary.lines.first) as Map)['latencyBucket'] == 'fast',
    'fast_boundary',
  );
  check(
    (jsonDecode(boundary.lines.last) as Map)['latencyBucket'] == 'slow',
    'upper_boundary',
  );
  print('PASS normal_event');

  final strict = ProductLog();
  check(
    !strict.recordFailure({
      'code': 'timeout',
      'latencyMs': 1,
      'authorization': 'Bearer fixture_secret',
    }),
    'unknown_fields_rejected',
  );
  check(
    !strict.recordFailure({
      'code': 'timeout',
      'latencyMs': 1,
      'correlationId': 'fixture_secret',
    }),
    'caller_id_rejected',
  );
  print('PASS unknown_and_caller_id');

  for (final value in [
    'timeout\r\nforged_event',
    'Bearer fixture_secret',
    'fixture_secret' * 10000,
    HostileError(),
    null,
  ]) {
    check(
      !strict.recordFailure({'code': value, 'latencyMs': 1}),
      'code_rejected',
    );
  }
  for (final value in [-1, 60001, '12', null]) {
    check(
      !strict.recordFailure({'code': 'timeout', 'latencyMs': value}),
      'latency_rejected',
    );
  }
  check(strict.lines.isEmpty, 'rejected_values_not_written');
  check(strict.metrics['rejected'] == 11, 'rejection_count');
  print('PASS crlf_oversize_types');

  final hostile = HostileError();
  final classified = ProductLog();
  check(classified.reportFailure(hostile, 0), 'hostile_classified');
  check(hostile.reads == 0, 'to_string_never_called');
  check(classified.lines.single.contains('unexpected'), 'fixed_error_code');
  print('PASS untrusted_exception');

  final bounded = ProductLog();
  for (var i = 0; i < 10; i++) {
    bounded.reportFailure(TimeoutException('fixture_secret'), 1);
  }
  check(bounded.lines.length == 3, 'bounded_sink');
  check(bounded.metrics['timeout'] == 10, 'metric_counts_valid_attempts');
  check(bounded.metrics['dropped'] == 7, 'overflow_count');
  check(
    bounded.metrics.keys.toSet().difference({
      'timeout',
      'unexpected',
      'rejected',
      'dropped',
    }).isEmpty,
    'fixed_cardinality',
  );
  for (final line in bounded.lines) {
    check(utf8.encode(line).length <= ProductLog.maxLineBytes, 'bounded_event');
    check(!line.contains('\r') && !line.contains('\n'), 'single_line');
  }
  var immutable = false;
  try {
    bounded.lines.add('forged');
  } on UnsupportedError {
    immutable = true;
  }
  check(immutable && bounded.lines.length == 3, 'read_only_snapshot');
  var metricsImmutable = false;
  final snapshot = bounded.metrics;
  try {
    snapshot['timeout'] = 999;
  } on UnsupportedError {
    metricsImmutable = true;
  }
  check(
    metricsImmutable && bounded.metrics['timeout'] == 10,
    'read_only_metrics',
  );
  print('PASS bounds_metrics_snapshot');
  print('ALL_CHECKS_PASSED');
}
