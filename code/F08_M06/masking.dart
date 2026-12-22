Map<String, String> maskSensitiveFields(Map<String, String> fields) {
  const allowed = {'label', 'email', 'token'};
  for (final key in fields.keys) {
    if (!allowed.contains(key)) throw ArgumentError('unknown field');
  }
  final masked = <String, String>{};
  for (final entry in fields.entries) {
    masked[entry.key] = entry.key == 'label' ? entry.value : '[REDACTED]';
  }
  return masked;
}
