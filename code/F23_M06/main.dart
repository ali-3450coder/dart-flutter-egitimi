String preview(String expectedChain, String chain, String target, int amount) {
  if (chain != expectedChain || target.trim().isEmpty || amount <= 0) {
    throw ArgumentError('İşlem önizlemesi geçersiz.');
  }
  return '$chain | $target | $amount birim';
}

void main() {
  print(preview('test-a', 'test-a', 'yerel-hedef', 2));
}
