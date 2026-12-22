Map<String, String> publicSummary(Map<String, String> profile) {
  const allowed = {'nickname', 'city', 'email', 'token'};
  for (final key in profile.keys) {
    if (!allowed.contains(key)) throw ArgumentError('unknown field');
  }
  final result = <String, String>{};
  for (final key in ['nickname', 'city']) {
    if (profile.containsKey(key)) result[key] = profile[key]!;
  }
  return result;
}
