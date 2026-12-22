import 'dart:isolate';

int invalidJob() {
  throw ArgumentError.value(-1, 'limit', 'negatif olamaz');
}

Future<void> main() async {
  try {
    await Isolate.run<int>(invalidJob);
  } on ArgumentError catch (error) {
    print('yakalandı: ${error.name}; değer: ${error.invalidValue}');
  }
  print('ana isolate sürüyor');
}
