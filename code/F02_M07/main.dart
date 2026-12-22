void main() {
  final stock = <String, int>{'Kalem': 3, 'Defter': 2};
  print(stock.length);
  print(stock['Kalem']);
  print(stock['Silgi']);
  stock['Kalem'] = 5;
  stock['Silgi'] = 1;
  print(stock.containsKey('Defter'));
  print(stock.containsValue(5));
  print(stock.remove('Defter'));
  print(stock.remove('Yok'));
  for (final entry in stock.entries) {
    print('${entry.key}: ${entry.value}');
  }
  for (final key in stock.keys) {
    print(key);
  }
  for (final value in stock.values) {
    print(value);
  }
}
