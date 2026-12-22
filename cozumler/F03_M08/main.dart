({String name, int count})? readOrder(Object? input) {
  if (input case {'name': String name, 'count': int count}
      when name.isNotEmpty && count >= 0) {
    return (name: name, count: count);
  }
  return null;
}

void main() {
  final result = readOrder({'name': 'Çay', 'count': 2});
  if (result != null) print('${result.name}: ${result.count}');
}
