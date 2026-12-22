String? nickname;

void main() {
  print(nickname ?? 'Konuk');
  nickname ??= 'Ada';
  print(nickname?.length);
  nickname ??= 'Dart';
  print(nickname);
}
