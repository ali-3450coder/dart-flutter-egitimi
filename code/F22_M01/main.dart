int availableInput(int window, int reservedOutput) {
  if (window <= 0 || reservedOutput < 0 || reservedOutput > window) {
    throw ArgumentError('Geçersiz bağlam bütçesi.');
  }
  return window - reservedOutput;
}

String chooseToken(int ticket) {
  if (ticket < 0 || ticket >= 10) {
    throw ArgumentError('Bilet 0 ile 9 arasında olmalı.');
  }
  return ticket < 7 ? ' açık' : ' kapalı';
}

void main() {
  print('Girdi bütçesi: ${availableInput(12, 4)}');
  print('Bilet 6:${chooseToken(6)}');
  print('Bilet 7:${chooseToken(7)}');
}
