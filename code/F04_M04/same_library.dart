part 'probe_part.dart';

class Probe {
  int _value = 1;

  int get value => _value;
}

void main() {
  final probe = Probe();
  print(probe._value);
  changeProbe(probe);
  print(probe.value);
}
