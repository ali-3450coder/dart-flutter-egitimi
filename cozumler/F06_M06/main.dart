import 'dart:async';

Future<void> main() async {
  final output = <String>[];
  final values = Stream<String>.fromIterable(['5', 'hata', '-2', '8'])
      .map<int>(int.parse)
      .handleError((Object error) {
        output.add('bozuk kayıt');
      }, test: (error) => error is FormatException)
      .where((value) => value >= 0)
      .asyncMap<String>((value) async {
        await Future<void>.value();
        return 'puan: ${value * 2}';
      });
  await for (final value in values) {
    output.add(value);
  }
  print(output);
}
