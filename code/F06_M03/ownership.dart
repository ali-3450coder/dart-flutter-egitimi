import 'dart:async';

Future<void> save() async {
  await Future<void>.delayed(Duration.zero);
  print('kayıt tamam');
}

Future<void> broken() async {
  unawaited(save());
}

Future<void> forwarded() {
  return save();
}

Future<void> main() async {
  await broken();
  print('bozuk sarmalayıcı bitti');
  await Future<void>.delayed(Duration.zero);
  await forwarded();
  print('doğru sarmalayıcı bitti');
}
