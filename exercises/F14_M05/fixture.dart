import 'dart:async';
import 'dart:convert';
import 'dart:io';

class Fixture {
  final HttpServer server;
  final List<Future<void>> jobs = [];
  final List<Object> errors = [];
  final List<WebSocket> peers = [];
  final List<String?> resumeHeaders = [];
  final firstEventRead = Completer<void>();
  bool firstResponseEnded = false;
  int connections = 0;
  Fixture._(this.server);

  static Future<Fixture> start() async {
    final fixture = Fixture._(
      await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
    );
    fixture.server.listen(
      (request) {
        // Hata dinleyicisi hemen bağlanır; jobs yalnız gözlenmiş Future tutar.
        fixture.jobs.add(
          fixture
              .handle(request)
              .then<void>(
                (_) {},
                onError: (Object error, StackTrace stack) {
                  fixture.errors.add(error);
                },
              ),
        );
      },
      onError: (Object error, StackTrace stack) {
        fixture.errors.add(error);
      },
    );
    return fixture;
  }

  Uri uri(String path) => Uri(
    scheme: 'http',
    host: server.address.address,
    port: server.port,
    path: path,
  );

  Future<void> handle(HttpRequest request) async {
    final response = request.response;
    switch (request.uri.path) {
      case '/snapshot':
        response.headers.contentType = ContentType.json;
        response.write('{"value":2}');
        await response.close();
      case '/events':
        resumeHeaders.add(request.headers.value('last-event-id'));
        response.headers.contentType = ContentType('text', 'event-stream');
        response.bufferOutput = false;
        final suffix = resumeHeaders.last == '1'
            ? 'id: 2\r\ndata: son\r\n\r\n'
            : '';
        final bytes = utf8.encode(
          ': comment\r\nid: 1\r\nevent: update\r\ndata: çay\r\ndata: sıcak\r\n\r\n$suffix',
        );
        // ç'nin UTF-8 byte'ları iki ayrı yazmaya bölünür.
        final cut = bytes.indexOf(0xc3) + 1;
        response.add(bytes.sublist(0, cut));
        await response.flush();
        response.add(bytes.sublist(cut));
        await response.flush();
        if (resumeHeaders.length == 1) {
          await firstEventRead.future;
          firstResponseEnded = true;
        }
        await response.close();
      case '/ws':
        final socket = await WebSocketTransformer.upgrade(request);
        peers.add(socket);
        final attempt = ++connections;
        final messages = StreamIterator<dynamic>(socket);
        try {
          // Mesaj gelmeden server ilerlemez: sleep yerine protokol handshake.
          if (!await messages.moveNext() || messages.current != 'subscribe') {
            throw StateError('subscribe_required');
          }
          socket.add('1');
          if (attempt > 1) socket.add('2');
          await socket.close(attempt == 1 ? 1011 : 1000, 'fixture');
        } finally {
          await messages.cancel();
        }
      default:
        response.statusCode = HttpStatus.badRequest;
        await response.close();
    }
  }

  Future<void> dispose() async {
    if (!firstEventRead.isCompleted) firstEventRead.complete();
    for (final peer in peers) {
      await peer.close(WebSocketStatus.goingAway);
    }
    await server.close(force: true);
    await Future.wait(jobs);
    if (errors.isNotEmpty) throw StateError('handler_errors: $errors');
  }
}
