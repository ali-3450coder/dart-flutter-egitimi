String? nickname;

void main() {
  print(nickname ?? 'Misafir');
  print(nickname);
  nickname ??= 'Ada';
  print(nickname?.length);
  nickname ??= 'Başka';
  print(nickname);
  nickname = '';
  print(nickname ?? 'Misafir');
}
