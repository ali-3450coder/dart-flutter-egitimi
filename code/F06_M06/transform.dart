import 'dart:async';

Future<void> main() async {
  final events = <String>[];
  final stream = Stream<String>.fromIterable(['2', 'bozuk', '-1', '3'])
      .map<int>((text) => int.parse(text))
      .handleError((Object error) {
        events.add('atlandı: FormatException');
      }, test: (error) => error is FormatException)
      .where((value) => value > 0)
      .asyncMap<String>((value) async {
        events.add('başla: $value');
        await Future<void>.value();
        return 'ölçüm: ${value * 10}';
      });
  await for (final label in stream) {
    events.add(label);
  }
  print(events);
}
