import 'dart:convert';

Future<Map<String, int>> summarize(
  Stream<int?> source, {
  required void Function(String) diagnose,
}) async {
  // TODO: yalnız bu işlevi tamamla; kaynak hatasını yutma.
  return {'accepted': 0, 'rejected': 0, 'total': 0};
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
