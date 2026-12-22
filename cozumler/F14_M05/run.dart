import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'fixture.dart';
import 'framing.dart';

void check(bool condition, String label) {
  if (!condition) throw StateError(label);
}

Future<T> observe<T>(Future<T> work) =>
    work.timeout(const Duration(seconds: 5));

Future<void> parserChecks() async {
  final wire = utf8.encode(
    '\uFEFF: comment\r\nid: 1\r\nevent: update\r\ndata: çay\r\ndata: sıcak\r\n\r\nid: 2\n\ndata: a\r\n\r\nid:\ndata: b\n\nid: bad\u0000id\ndata: c\n\ndata: unfinished',
  );
  // Her byte ayrı chunk: karakter ve CRLF sınırları parçalanır.
  final events = await parseEvents(
    Stream.fromIterable(wire.map((byte) => [byte])),
  ).toList();
  check(events.length == 4, 'framing_count');
  check(events[0].id == '1' && events[0].type == 'update', 'event_fields');
  check(events[0].data == 'çay\nsıcak', 'utf8_multiline');
  check(events[1].id == '2' && events[1].type == 'message', 'id_persistence');
  check(events[2].id.isEmpty && events[3].id.isEmpty, 'id_reset_nul');
  for (final bytes in [
    <int>[255],
    List<int>.filled(4097, 97),
  ]) {
    var rejected = false;
    try {
      await parseEvents(Stream.value(bytes)).toList();
    } on FormatException {
      rejected = true;
    }
    check(rejected, 'malformed_or_oversize_accepted');
  }
  final gate = SequenceGate();
  check(gate.accept(1) && !gate.accept(1), 'duplicate accepted');
  var gap = false;
  try {
    gate.accept(3);
  } on FormatException {
    gap = true;
  }
  check(gap && gate.last == 1, 'gap_accepted');
  print('PASS: bytewise UTF8 CRLF multiline id reset EOF limits duplicate gap');
}

Future<void> networkChecks() async {
  final fixture = await Fixture.start();
  final client = HttpClient();
  try {
    final request = await observe(client.getUrl(fixture.uri('/snapshot')));
    final response = await observe(request.close());
    check(response.statusCode == 200, 'snapshot_status');
    final body = await observe(response.transform(utf8.decoder).join());
    check(body == '{"value":2}', 'snapshot_body');
    print('PASS: REST real HTTP request response snapshot');

    final sseGate = SequenceGate();
    final accepted = <String>[];
    for (var attempt = 0; attempt < 2; attempt++) {
      final request = await observe(client.getUrl(fixture.uri('/events')));
      if (sseGate.last > 0) {
        request.headers.set('Last-Event-ID', '${sseGate.last}');
      }
      final response = await observe(request.close());
      check(response.statusCode == 200, 'sse_status');
      check(
        response.headers.contentType?.mimeType == 'text/event-stream',
        'sse_content_type',
      );
      final events = StreamIterator<Event>(parseEvents(response));
      try {
        while (await observe(events.moveNext())) {
          final event = events.current;
          if (sseGate.accept(int.parse(event.id))) accepted.add(event.data);
          if (attempt == 0 && !fixture.firstEventRead.isCompleted) {
            check(!fixture.firstResponseEnded, 'event_after_eof');
            fixture.firstEventRead.complete();
          }
        }
      } finally {
        await events.cancel();
      }
    }
    check(accepted.join('|') == 'çay\nsıcak|son', 'sse_replay');
    check(
      fixture.resumeHeaders.length == 2 &&
          fixture.resumeHeaders[0] == null &&
          fixture.resumeHeaders[1] == '1',
      'last_event_id',
    );
    print(
      'PASS: real SSE before EOF UTF8 replay Last-Event-ID bounded two requests',
    );

    var rejected = false;
    try {
      final unexpected = await observe(
        WebSocket.connect(
          fixture.uri('/reject').replace(scheme: 'ws').toString(),
        ),
      );
      await unexpected.close();
    } on WebSocketException {
      rejected = true;
    }
    check(rejected, 'upgrade_error_missing');
    print('PASS: real rejected WebSocket upgrade observed');

    final wsGate = SequenceGate();
    final values = <int>[];
    final closeCodes = <int?>[];
    for (var attempt = 0; attempt < 2; attempt++) {
      final socket = await observe(
        WebSocket.connect(fixture.uri('/ws').replace(scheme: 'ws').toString()),
      );
      final messages = StreamIterator<dynamic>(socket);
      try {
        socket.add('subscribe');
        while (await observe(messages.moveNext())) {
          final message = messages.current;
          if (message is! String) throw const FormatException('text_required');
          final id = int.parse(message);
          if (wsGate.accept(id)) values.add(id);
        }
        closeCodes.add(socket.closeCode);
        if (socket.closeCode == WebSocketStatus.normalClosure) break;
        check(socket.closeCode == 1011, 'unexpected_close');
      } finally {
        await messages.cancel();
        await socket.close();
      }
    }
    check(values.join(',') == '1,2', 'ws_replay');
    check(closeCodes.join(',') == '1011,1000', 'close_codes');
    check(fixture.connections == 2, 'unbounded_reconnect');
    print('PASS: real WebSocket duplex 1011 reconnect duplicate 1000 close');
  } finally {
    client.close(force: true);
    await fixture.dispose();
  }
  print('PASS: handlers observed HTTP client sockets and server cleaned');
}

Future<void> main() async {
  await parserChecks();
  await networkChecks();
}
