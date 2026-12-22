import 'dart:async';
import 'dart:io';

final class Cancelled implements Exception {
  const Cancelled();
}

final class Wire {
  const Wire(this.status, this.retryAfter, this.bytes);
  final int status;
  final String? retryAfter;
  final List<int> bytes;
}

final class RequestTask {
  RequestTask._(this.request);
  final HttpClientRequest request;
  final headers = Completer<void>();
  final firstChunk = Completer<void>();
  StreamIterator<List<int>>? iterator;
  bool cancelled = false;
  late final Future<Wire> result;

  static Future<RequestTask> start(HttpClient client, Uri uri) async {
    final task = RequestTask._(await client.getUrl(uri));
    task.request.followRedirects = false;
    task.result = task.read();
    return task;
  }

  Future<void> cancel() async {
    cancelled = true;
    request.abort(const Cancelled());
    await iterator?.cancel();
  }

  Future<Wire> read() async {
    final response = await request.close();
    iterator = StreamIterator(response);
    headers.complete();
    final bytes = <int>[];
    try {
      while (await iterator!.moveNext()) {
        if (cancelled) throw const Cancelled();
        if (bytes.length + iterator!.current.length > 2048) {
          throw StateError('response_limit');
        }
        bytes.addAll(iterator!.current);
        if (!firstChunk.isCompleted) firstChunk.complete();
      }
      if (cancelled) throw const Cancelled();
      return Wire(
        response.statusCode,
        response.headers.value('retry-after'),
        List.unmodifiable(bytes),
      );
    } finally {
      await iterator!.cancel();
    }
  }
}
