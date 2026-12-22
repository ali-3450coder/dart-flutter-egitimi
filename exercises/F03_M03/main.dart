String greet({required String name, String prefix = 'Merhaba'}) {
  return '$prefix $name';
}

void main() {
  print(greet(name: 'İpek'));
}
