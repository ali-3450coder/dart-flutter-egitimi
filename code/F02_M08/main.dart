List<String> menu(bool signedIn) {
  return <String>['Ana sayfa', if (signedIn) 'Profil' else 'Giriş'];
}

void main() {
  print(menu(false));
  print(menu(true));
  final numbers = <int>[1, 2, 3, 4];
  final squares = <int>[
    for (final number in numbers)
      if (number % 2 == 0) number * number,
  ];
  print(squares);
  final labels = <String, int>{
    for (final number in numbers) 'N$number': number,
  };
  print(labels);
}
