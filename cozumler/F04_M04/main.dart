class Volume {
  int _value = 0;

  Volume(int initial) {
    value = initial;
  }

  int get value => _value;

  set value(int next) {
    if (next < 0 || next > 10) {
      throw ArgumentError('Ses 0..10 olmalı');
    }
    _value = next;
  }

  bool get isSilent => _value == 0;
}

void main() {
  final volume = Volume(3);
  volume.value = 10;
  print(volume.value);
  volume.value = 0;
  print(volume.isSilent);
}
