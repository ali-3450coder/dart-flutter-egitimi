import 'dart:isolate';

Future<void> main() async {
  final receiver = ReceivePort();
  try {
    receiver.sendPort.send(receiver);
  } finally {
    receiver.close();
  }
}
