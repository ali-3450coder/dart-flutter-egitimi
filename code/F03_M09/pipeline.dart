typedef Item = ({String name, int count});
typedef NameRule = bool Function(String);

Item? decode(Object? input) {
  if (input case {'name': String name, 'count': int count}
      when name.isNotEmpty && count >= 0) {
    return (name: name, count: count);
  }
  return null;
}

({int total, int rejected}) summarize(
  List<Object?> inputs, {
  required NameRule acceptName,
  int maxCount = 10,
}) {
  var total = 0;
  var rejected = 0;
  for (final input in inputs) {
    final item = decode(input);
    if (item == null || item.count > maxCount || !acceptName(item.name)) {
      rejected++;
      continue;
    }
    total += item.count;
  }
  return (total: total, rejected: rejected);
}

void main() {
  final inputs = <Object?>[
    {'name': 'Çay', 'count': 2},
    {'name': 'Su', 'count': 0},
    {'name': 'Çay', 'count': 11},
    {'name': 'Çay', 'count': -1},
    null,
  ];
  final result = summarize(inputs, acceptName: (name) => name == 'Çay');
  print('${result.total} / ${result.rejected}');
}
