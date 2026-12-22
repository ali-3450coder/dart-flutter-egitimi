typedef Explanation = ({String text, List<String> sources});
typedef Adapter = Object? Function(String eventId);

Explanation? explain(String eventId, Set<String> visible, Adapter adapter) {
  if (!visible.contains(eventId)) return null;
  final data = adapter(eventId);
  if (data is! Map<String, Object?> || data.length != 2) return null;
  final text = data['text'];
  final sources = data['sources'];
  if (text is! String ||
      text.trim().isEmpty ||
      text.length > 240 ||
      sources is! List ||
      sources.isEmpty ||
      sources.length > 4) {
    return null;
  }
  final selected = <String>{};
  for (final source in sources) {
    if (source is! String ||
        !visible.contains(source) ||
        !selected.add(source)) {
      return null;
    }
  }
  return (text: text.trim(), sources: List.unmodifiable(selected));
}

void main() {
  final result = explain('a', {'a', 'b'}, (id) {
    return {
      'text': 'Bakım kaydı görüntülendi.',
      'sources': [id, 'b'],
    };
  });
  print(result?.text);
  print(result?.sources.join(', '));
}
