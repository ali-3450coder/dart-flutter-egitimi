String label(bool? connected) {
  return switch (connected) {
    true => 'Bağlı',
    false => 'Kopuk',
    null => 'Bilinmiyor',
  };
}

void main() {
  print(label(true));
  print(label(false));
  print(label(null));
}
