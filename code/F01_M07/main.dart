String? nickname;

void main() {
  print(nickname);
  nickname = '';
  print('Boş metin: "$nickname"');
  nickname = 'Öğrenci';
  print(nickname);
  nickname = null;
  print(nickname);
}
