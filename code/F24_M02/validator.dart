int? readLimit(Uri uri) {
  final values = uri.queryParametersAll['limit'];
  if (values == null || values.length != 1) return null;
  final limit = int.tryParse(values.single, radix: 10);
  if (limit == null || limit < 1 || limit > 20) return null;
  return limit;
}
