String? nickname;

void main() {
  print(nickname);
  nickname = '';
  print('Etiket: "$nickname"');
  nickname = 'Ada';
  print(nickname);
  nickname = null;
  print(nickname);
}
