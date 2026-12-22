void main() {
  Object actual = <int>[1];
  final same = actual as List<int>;
  same.add(2);
  print(actual);
  final raw = <Object>[1, 'iki'];
  print(raw is List<int>);
  try {
    raw as List<int>;
  } on TypeError {
    print('as reddedildi');
  }
  final view = raw.cast<int>();
  print(view.first);
  try {
    print(view[1]);
  } on TypeError {
    print('gecikmeli okuma reddedildi');
  }
  try {
    List<int>.from(raw);
  } on TypeError {
    print('kopya oluşturulurken reddedildi');
  }
  final source = <int>[3];
  final alias = source.cast<num>();
  final copy = List<num>.of(source, growable: false);
  source[0] = 4;
  print(alias.first);
  print(copy.first);
  try {
    alias.add(1.5);
  } on TypeError {
    print('kaynak türü yazımı reddetti');
  }
}
