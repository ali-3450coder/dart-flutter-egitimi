List<String> labelsFor(String id, List<({String entryId, String label})> rows) {
  return rows
      .where((row) => row.entryId == id)
      .map((row) => row.label)
      .toList();
}
