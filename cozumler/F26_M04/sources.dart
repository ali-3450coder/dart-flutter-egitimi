bool sourcesAllowed(List<String> sources, Set<String> visible) {
  return sources.isNotEmpty &&
      sources.every(visible.contains) &&
      sources.toSet().length == sources.length;
}
