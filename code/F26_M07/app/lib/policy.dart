List<String>? visibleSources(List<String> proposed, Set<String> visible) {
  if (proposed.isEmpty || proposed.length > 4) return null;
  if (proposed.toSet().length != proposed.length) return null;
  if (!proposed.every(visible.contains)) return null;
  return List.unmodifiable(proposed);
}
