String label(bool approved) {
  return switch (approved) {
    true => 'Onay',
    false => 'Ret',
  };
}

void main() {
  print(label(true));
  print(label(false));
}
