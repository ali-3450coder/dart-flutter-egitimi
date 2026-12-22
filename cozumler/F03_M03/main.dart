String deliveryLabel({
  required String recipient,
  required String? note,
  int copies = 1,
}) {
  if (copies <= 0) {
    return 'Geçersiz adet';
  }
  return '$recipient | $copies | ${note ?? "Not yok"}';
}

void main() {
  print(deliveryLabel(recipient: 'İpek', note: null));
  print(deliveryLabel(note: 'Kapı', recipient: 'İpek', copies: 2));
  print(deliveryLabel(recipient: 'İpek', note: '', copies: 0));
  print(deliveryLabel(recipient: 'İpek', note: '', copies: 1));
}
