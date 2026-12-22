void main() {
  final original = <int>[1, 2];
  final alias = original;
  final copy = List<int>.of(original);
  alias.add(3);
  if (!identical(original, alias)) throw StateError('alias koptu');
  if (identical(original, copy)) throw StateError('kopya oluşmadı');
  if ('$original' != '[1, 2, 3]' || '$copy' != '[1, 2]') {
    throw StateError('paylaşım sözleşmesi bozuldu');
  }
  print('asıl: $original; alias: $alias; kopya: $copy');
  List<int>? temporary = original;
  temporary = null;
  if (temporary != null) throw StateError('referans bırakılmadı');
  print('geçici: $temporary; asıl hâlâ: $original');
}
