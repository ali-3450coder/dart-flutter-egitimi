String label(bool? approved) {
  return switch (approved) {
    true => 'Onay',
    false => 'Ret',
    null => 'Karar yok',
  };
}

void main() {
  print(label(true));
  print(label(false));
  print(label(null));
}
