bool allowDisplay(String chain, String expected, bool active) {
  return chain == expected && active;
}

void main() {
  print(allowDisplay('demo-a', 'demo-a', true) ? 'Yerel blok hazır.' : 'Ret');
}
