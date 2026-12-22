bool acceptsPage(String? value) {
  if (value == null) return false;
  final page = int.tryParse(value, radix: 10);
  return page != null && page >= 1 && page <= 5;
}
