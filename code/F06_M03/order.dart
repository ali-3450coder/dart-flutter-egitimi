import 'dart:async';

Future<String> readName() async {
  print('okuma başladı');
  await Future<void>.delayed(Duration.zero);
  return 'Öğrenci';
}

Future<String> createMessage() async {
  final name = await readName();
  print('isim hazır');
  return 'Merhaba $name 😀';
}

Future<void> main() async {
  final message = createMessage();
  print('çağıran devam etti');
  print(await message);
}
