import 'events.dart';

Future<Map<String, Object>> analyzeEvents(
  Stream<List<int>> source, {
  String? level,
}) async {
  if (level != null &&
      level != 'info' &&
      level != 'warning' &&
      level != 'error') {
    throw ArgumentError('geçersiz iç filtre');
  }
  var accepted = 0;
  var matched = 0;
  final levels = {'info': 0, 'warning': 0, 'error': 0};
  await for (final event in readEvents(source)) {
    accepted++;
    if (level == null || event.level == level) {
      matched++;
      levels[event.level] = levels[event.level]! + 1;
    }
  }
  return {
    'accepted': accepted,
    'rejected': 0,
    'matched': matched,
    'levels': levels,
  };
}
