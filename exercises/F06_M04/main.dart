import 'dart:async';

Future<String> readLabel(String label) async {
  await Future<void>.delayed(Duration.zero);
  return label;
}

Future<void> main() async {
  print(await readLabel('A'));
}
