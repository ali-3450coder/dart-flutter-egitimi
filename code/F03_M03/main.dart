String makeLabel({required String name, int copies = 1, String? note}) {
  return '$name | $copies | ${note ?? "Not yok"}';
}

String mark({required String? value}) {
  return value ?? 'Boş';
}

void main() {
  print(makeLabel(name: 'Çağrı'));
  print(makeLabel(copies: 2, name: 'İpek', note: 'Acil'));
  print(makeLabel(name: 'İpek', note: null));
  print(mark(value: null));
  print(mark(value: 'Hazır'));
}
