import 'dart:async';

Future<String> readText(String input) async {
  await Future<void>.delayed(Duration.zero);
  return input;
}

Future<void> main() async {
  print(await readText('42'));
}
