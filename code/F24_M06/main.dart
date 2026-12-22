import 'dart:convert';
import 'dart:io';

import 'buffer.dart';

Future<void> main() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final handlers = server.transform(WebSocketTransformer()).listen((socket) {
    final queue = EventBuffer(2);
    socket.listen((frame) {
      if (frame == 'take') {
        final next = queue.take();
        socket.add(
          next == null
              ? '{"type":"empty"}'
              : jsonEncode({'type': 'event', 'value': next}),
        );
      } else if (frame is String && frame.startsWith('offer:')) {
        socket.add(
          queue.offer(frame.substring(6))
              ? '{"type":"accepted"}'
              : '{"type":"busy"}',
        );
      } else {
        socket.add('{"type":"invalid"}');
      }
    });
  });
  try {
    final socket = await WebSocket.connect('ws://127.0.0.1:${server.port}');
    try {
      for (final frame in [
        'offer:a',
        'offer:b',
        'offer:c',
        'take',
        'take',
        'take',
      ]) {
        socket.add(frame);
      }
      await for (final response in socket.take(6)) {
        print(response);
      }
    } finally {
      await socket.close();
    }
  } finally {
    await handlers.cancel();
    await server.close(force: true);
  }
}
