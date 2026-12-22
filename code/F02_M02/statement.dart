void show(String command) {
  switch (command) {
    case 'start':
      print('Başlat');
    case 'stop':
      print('Durdur');
    default:
      print('Bilinmiyor');
  }
}

void main() {
  show('start');
  show('stop');
  show('START');
}
