import 'dart:async';

Future<String> readText(String input) async {
  await Future<void>.delayed(Duration.zero);
  return input;
}

Future<int> readScore(String input) async {
  final text = await readText(input);
  final score = int.parse(text);
  if (score < 0) {
    throw RangeError('puan negatif');
  }
  return score;
}

Future<void> showScore(String input) async {
  try {
    print('Puan: ${await readScore(input)}');
  } on FormatException {
    print('Geçersiz sayı');
  } catch (error) {
    print('Reddedildi: ${error.runtimeType}');
  } finally {
    print('Deneme bitti');
  }
}

Future<void> main() async {
  for (final input in ['42', 'bozuk', '-1']) {
    await showScore(input);
  }
}
