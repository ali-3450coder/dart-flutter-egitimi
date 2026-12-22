Map<String, String> minimize(Map<String, String> form) {
  final task = form['task']?.trim();
  if (task == null || task.isEmpty) {
    throw ArgumentError('Görev gerekli.');
  }
  return {'task': task};
}
