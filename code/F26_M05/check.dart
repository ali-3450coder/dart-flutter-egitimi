import 'main.dart';

void main() {
  const event = (team: 'a', title: 'Sentetik iç başlık');
  final anonymous = readEvent(null, event, true);
  final other = readEvent((team: 'b', role: Role.analyst), event, false);
  final reader = readEvent((team: 'a', role: Role.reader), event, false);
  final restricted = readEvent((team: 'a', role: Role.reader), event, true);
  final analyst = readEvent((team: 'a', role: Role.analyst), event, true);
  if (anonymous.result != 'unauthenticated' ||
      other.result != 'forbidden' ||
      reader.result != 'allowed' ||
      restricted.result != 'forbidden' ||
      analyst.title != event.title ||
      [
        anonymous,
        other,
        reader,
        restricted,
      ].any((item) => item.title != null) ||
      [
        anonymous,
        other,
        restricted,
      ].any((item) => item.audit != 'read denied') ||
      [reader, analyst].any((item) => item.audit != 'read allowed')) {
    throw StateError('Rol, nesne veya denetim kaydı sözleşmesi uyuşmadı.');
  }
  print('Rol, nesne ve kayıt sınırları doğrulandı.');
}
