final class Tags {
  final List<String> values;
  Tags(List<String> input) : values = List.unmodifiable(input);

  @override
  bool operator ==(Object other) {
    if (other is! Tags || values.length != other.values.length) return false;
    for (var i = 0; i < values.length; i++) {
      if (values[i] != other.values[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(values);

  @override
  String toString() => 'Tags(${values.join(', ')})';
}

void main() {
  final input = ['Dart', 'Öykü'];
  final first = Tags(input);
  input[0] = 'değişti';
  final second = Tags(['Dart', 'Öykü']);
  print(first);
  print(first == second);
  print(first.hashCode == second.hashCode);
  print(first == Tags(['Öykü', 'Dart']));
  print({first, second}.length);
}
