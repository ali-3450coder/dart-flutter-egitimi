String readList(Object? input) {
  if (input case [int first, ...var rest]) {
    return '$first / $rest';
  }
  return 'liste reddedildi';
}

String readMap(Object? input) {
  if (input case {'name': String name, 'age': int age} when age >= 0) {
    return '$name / $age';
  }
  return 'map reddedildi';
}

void main() {
  print(readList(<Object?>[1, 'ek', null]));
  print(readList(<int>[1]));
  print(readList(<int>[]));
  print(readList(<String>['1']));
  print(readMap({'name': 'Ece', 'age': 20, 'extra': true}));
  print(readMap({'name': 'Ece'}));
  print(readMap({'name': 'Ece', 'age': null}));
  print(readMap({'name': 'Ece', 'age': -1}));
}
