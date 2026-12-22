import 'collect.dart';

Future<void> main() async {
  final stream = Stream.fromIterable(['Kısa', ' yanıt', ' fazlalık']);
  final chunks = await collect(stream, const Duration(seconds: 1), 2);
  print(chunks.join());
}
