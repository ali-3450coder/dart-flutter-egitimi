import 'meter.dart';

void main() {
  final meter = Meter(40);
  print(meter.level);
  meter.level += 2;
  print(meter.level);
  print(meter.remaining);
  meter.level = 100;
  print(meter.remaining);
}
