import 'events.dart';
import 'failure.dart';
import 'lines.dart';

Future<Map<String, Object>> analyzeEvents(
  Stream<List<int>> source, {
  String? level,
  required void Function(String) diagnose,
}) async {
  if (level != null && !['info', 'warning', 'error'].contains(level)) {
    throw ArgumentError('geçersiz iç filtre');
  }
  var accepted = 0;
  var rejected = 0;
  var matched = 0;
  var number = 0;
  final levels = {'info': 0, 'warning': 0, 'error': 0};
  await for (final bytes in frameLines(source)) {
    number++;
    final Event event;
    try {
      event = parseEvent(bytes, number);
    } on InputFailure catch (error) {
      if (error.code != 'INVALID_RECORD') rethrow;
      rejected++;
      if (rejected <= 20) {
        diagnose('INVALID_RECORD line=$number\n');
      } else if (rejected == 21) {
        diagnose('DIAGNOSTICS_TRUNCATED\n');
      }
      continue;
    }
    accepted++;
    if (level == null || event.level == level) {
      matched++;
      levels[event.level] = levels[event.level]! + 1;
    }
  }
  return {
    'accepted': accepted,
    'rejected': rejected,
    'matched': matched,
    'levels': levels,
  };
}
