import 'dart:io';

final class PolicyIssue implements Exception {
  const PolicyIssue(this.code);
  final String code;
  @override
  String toString() => 'PolicyIssue($code)';
}

final class PageReply {
  const PageReply(this.status, this.body, [this.retryAfter]);
  final int status;
  final Object? body;
  final String? retryAfter;
}

int? retryDelay(String? header, DateTime now) {
  if (header == null || header.length > 80) return null;
  final value = header.trim();
  final int milliseconds;
  if (RegExp(r'^\d+$').hasMatch(value)) {
    final seconds = int.tryParse(value);
    if (seconds == null || seconds > 5) return null;
    milliseconds = seconds * 1000;
  } else {
    try {
      final delta = HttpDate.parse(value)
          .difference(now.toUtc())
          .inMilliseconds;
      milliseconds = delta < 0 ? 0 : delta;
    } on HttpException {
      return null;
    }
  }
  return milliseconds <= 5000 ? milliseconds : null;
}

Future<PageReply> retryGet({
  required String method,
  required Future<PageReply> Function(int remainingMs) fetch,
  required int Function() elapsedMs,
  required DateTime Function() utcNow,
  required Future<void> Function(int milliseconds) wait,
  int maxAttempts = 3,
  int budgetMs = 5000,
}) async {
  if (method != 'GET') throw const PolicyIssue('get_only');
  if (maxAttempts < 1 || maxAttempts > 4 || budgetMs < 1 || budgetMs > 10000) {
    throw const PolicyIssue('invalid_policy');
  }
  final start = elapsedMs();
  for (var attempt = 1; attempt <= maxAttempts; attempt++) {
    final remaining = budgetMs - (elapsedMs() - start);
    if (remaining <= 0) throw const PolicyIssue('budget');
    final reply = await fetch(remaining);
    if (elapsedMs() - start >= budgetMs) throw const PolicyIssue('budget');
    if (reply.status != 429 && reply.status != 503) return reply;
    if (attempt == maxAttempts) return reply;
    final backoff = 100 * (1 << (attempt - 1));
    final retry = reply.retryAfter == null && reply.status == 503
        ? backoff
        : retryDelay(reply.retryAfter, utcNow());
    if (retry == null) return reply;
    final delay = retry > backoff ? retry : backoff;
    final left = budgetMs - (elapsedMs() - start);
    if (delay >= left) throw const PolicyIssue('budget');
    await wait(delay);
  }
  throw StateError('unreachable');
}

Uri checkedNext(Uri first, String raw) {
  if (raw.isEmpty || raw.length > 200) throw const PolicyIssue('next');
  final Uri next;
  try {
    next = first.resolve(raw);
  } on FormatException {
    throw const PolicyIssue('next');
  }
  final query = next.queryParametersAll;
  final values = query['cursor'];
  if (next.scheme != first.scheme ||
      next.host != first.host ||
      next.port != first.port ||
      next.userInfo.isNotEmpty ||
      next.hasFragment ||
      next.path != '/pages' ||
      query.length != 1 ||
      values == null ||
      values.length != 1 ||
      !RegExp(r'^[a-z0-9]{1,16}$').hasMatch(values.single)) {
    throw const PolicyIssue('next');
  }
  return next;
}

Future<List<int>> collectPages(
  Uri first,
  Future<PageReply> Function(Uri) get, {
  int maxPages = 3,
}) async {
  if (first.path != '/pages' ||
      first.hasQuery ||
      first.hasFragment ||
      first.userInfo.isNotEmpty ||
      (first.scheme != 'http' && first.scheme != 'https') ||
      first.host.isEmpty ||
      maxPages < 1 ||
      maxPages > 5) {
    throw const PolicyIssue('first_page');
  }
  var uri = first;
  final seen = <String>{};
  final ids = <int>{};
  final output = <int>[];
  for (var page = 0; page < maxPages; page++) {
    if (!seen.add(uri.toString())) throw const PolicyIssue('page_loop');
    final reply = await get(uri);
    final body = reply.body;
    if (reply.status != 200 ||
        body is! Map<String, dynamic> ||
        body.length != 2 ||
        !body.containsKey('items') ||
        !body.containsKey('next')) {
      throw const PolicyIssue('page_shape');
    }
    final items = body['items'];
    if (items is! List || items.length > 2) throw const PolicyIssue('items');
    for (final id in items) {
      if (id is! int || id < 1 || id > 1000) throw const PolicyIssue('item');
      if (!ids.add(id)) throw const PolicyIssue('duplicate');
      output.add(id);
    }
    final next = body['next'];
    if (next == null) return List.unmodifiable(output);
    if (next is! String) throw const PolicyIssue('next');
    uri = checkedNext(first, next);
  }
  throw const PolicyIssue('max_pages');
}
