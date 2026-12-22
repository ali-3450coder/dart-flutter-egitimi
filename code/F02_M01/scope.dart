void show(bool approved) {
  var message = 'Bekliyor';
  if (approved) {
    final detail = 'Onaylandı';
    message = detail;
    print(detail);
  } else {
    message = 'Reddedildi';
  }
  print(message);
}

void main() {
  show(true);
  show(false);
}
