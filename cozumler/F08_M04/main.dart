import 'dart:convert';

Future<Map<String, int>> summarize(
  Stream<int?> source, {
  required void Function(String) diagnose,
}) async {
  var accepted = 0;
  var rejected = 0;
  var total = 0;
  var number = 0;
  await for (final value in source) {
    number++;
    if (value == null || value < 1 || value > 9) {
      rejected++;
      if (rejected <= 2) {
        diagnose('INVALID item=$number\n');
      } else if (rejected == 3) {
        diagnose('TRUNCATED\n');
      }
      continue;
    }
    accepted++;
    total += value;
  }
  return {'accepted': accepted, 'rejected': rejected, 'total': total};
}

Future<int> execute(
  Stream<int?> source, {
  required void Function(String) out,
  required void Function(String) err,
}) async {
  final Map<String, int> report;
  try {
    report = await summarize(source, diagnose: err);
  } on FormatException {
    err('SOURCE\n');
    return 3;
  } catch (_) {
    err('INTERNAL\n');
    return 3;
  }
  out('${jsonEncode(report)}\n');
  return report['rejected'] == 0 ? 0 : 1;
}
