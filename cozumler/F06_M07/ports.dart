import 'dart:isolate';

void worker(List<Object> request) {
  final reply = request[0] as SendPort;
  final values = request[1] as List<int>;
  if (values.isEmpty) return;
  for (final value in values) {
    if (value < 0) throw StateError('negatif kayıt');
  }
  values.add(4);
  var total = 0;
  for (final value in values) {
    total += value * value;
  }
  reply.send(total);
}

Future<void> execute(List<int> input) async {
  final events = ReceivePort();
  Isolate? isolate;
  var exited = false;
  int? result;
  String? failure;
  String? failureStack;
  try {
    isolate = await Isolate.spawn<List<Object>>(
      worker,
      [events.sendPort, input],
      onError: events.sendPort,
      onExit: events.sendPort,
      errorsAreFatal: true,
      debugName: 'tek-iş',
    );
    await for (final message in events) {
      if (message == null) {
        exited = true;
        break;
      } else if (message is int) {
        result = message;
      } else if (message is List) {
        failure = message[0] as String;
        failureStack = message[1] as String?;
      }
    }
    if (failure != null) {
      print('worker hatası: $failure');
      print('iz sağlandı: ${failureStack?.isNotEmpty ?? false}');
    } else if (result != null) {
      print('yanıt: $result');
    } else {
      throw StateError('yanıtsız kapanış');
    }
    print('ana liste: $input; çıkış: $exited');
  } finally {
    if (!exited) isolate?.kill(priority: Isolate.immediate);
    events.close();
  }
}

Future<void> main() async {
  await execute([1, 2, 3]);
  await execute([-1]);
  try {
    await execute([]);
  } on StateError catch (error) {
    print(error.message);
  }
}
