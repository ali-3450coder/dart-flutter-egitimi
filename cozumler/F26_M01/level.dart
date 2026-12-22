Set<String> acceptedLevels(Iterable<String> incoming) {
  return incoming.where({'info', 'warning'}.contains).toSet();
}
