import 'validator.dart';

/// `readLimit` ile aynı aralığı (1..20) uygular ama `int.tryParse`'ın kabul
/// ettiği `+` işareti ve çevresindeki boşluğu reddeder. Önce karakter kümesini
/// `RegExp` ile denetler, ancak sayıya çevirmeden önce.
int? readLimitStrict(Uri uri) {
  final values = uri.queryParametersAll['limit'];
  if (values == null || values.length != 1) return null;
  final text = values.single;
  if (!RegExp(r'^[0-9]+$').hasMatch(text)) return null;
  final limit = int.parse(text, radix: 10);
  if (limit < 1 || limit > 20) return null;
  return limit;
}

void main() {
  for (final query in ['limit=+5', 'limit=%205', 'limit=05', 'limit=5']) {
    final uri = Uri.parse('/items?$query');
    print('$query -> loose=${readLimit(uri)} strict=${readLimitStrict(uri)}');
  }
}
