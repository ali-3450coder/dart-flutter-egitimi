bool validTitle(String title) {
  final clean = title.trim();
  return clean.isNotEmpty && clean.length <= 80;
}
