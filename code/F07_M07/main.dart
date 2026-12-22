import 'buffer.dart';

void main(List<String> args) {
  final buffer = NativeBuffer(args.single);
  print('byte kopyası: ${buffer.read(4)}');
  print('canlı native blok: ${buffer.liveCount}');
}
