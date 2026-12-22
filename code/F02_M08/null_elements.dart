List<String> selected(String? first, String? second) {
  return <String>[?first, ?second];
}

Map<String, int> pair(String? key, int? value) {
  return <String, int>{?key: ?value};
}

void main() {
  print(selected(null, 'Ada'));
  print(selected(null, null));
  print(selected('', 'Ece'));
  print(pair('puan', 0));
  print(pair(null, 4));
  print(pair('puan', null));
  String? key;
  int? value;
  print(<String, int?>{?key: value});
  print(<String?, int>{key: ?value});
  print(<String>{?key});
}
