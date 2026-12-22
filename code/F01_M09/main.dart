void main() {
  Object value = 'Dart';
  print(value);
  value = 42;
  print(value);
  Object? optional = null;
  print(optional);
  dynamic unchecked = 'Dart';
  print(unchecked.length);
  unchecked = 42;
  print(unchecked);
  var untyped;
  print(untyped);
  untyped = 'Ağ';
  print(untyped.length);
}
