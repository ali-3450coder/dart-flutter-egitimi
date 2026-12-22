Map<String, String> modelInput(Map<String, String> form) {
  final topic = form['topic']?.trim();
  if (topic == null || topic.isEmpty) {
    throw ArgumentError('Konu gerekli.');
  }
  return {'topic': topic};
}

({int passed, int total}) score(Map<String, bool> cases) {
  return (
    passed: cases.values.where((passed) => passed).length,
    total: cases.length,
  );
}

void main() {
  final request = modelInput({'topic': ' Kurulum ', 'email': 'sentetik'});
  final result = score({
    'topic': request['topic'] == 'Kurulum',
    'fields': request.length == 1 && !request.containsKey('email'),
  });
  print('Geçen kontrol: ${result.passed}/${result.total}');
}
