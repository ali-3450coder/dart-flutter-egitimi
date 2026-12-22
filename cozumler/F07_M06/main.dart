String label(int value, {String prefix = 'value'}) {
  return '$prefix=$value';
}

void main() {
  print(label(7));
  print(label(7, prefix: 'sayı'));
}
