String label(int value) {
  // TODO: mevcut label(value) çağrılarını koruyarak isteğe bağlı prefix ekle.
  return 'value=$value';
}

void main() {
  print(label(7));
}
