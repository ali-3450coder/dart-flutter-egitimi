import 'dart:convert';

import 'main.dart';

List<Map<String, String>> toExternalRows(String jsonLines) {
  return const LineSplitter()
      .convert(jsonLines)
      .where((line) => line.trim().isNotEmpty)
      .map((line) => jsonDecode(line) as Map<String, Object?>)
      .map(parseSummary)
      .map((row) => {'id': row.id, 'source': row.source, 'level': row.level})
      .toList();
}

void main() {
  const feed =
      '{"id":"evt-1","source":"service","level":"warning","internalNote":"dahili"}\n'
      '{"id":"evt-2","source":"worker","level":"info"}\n';
  final external = toExternalRows(feed);
  print(jsonEncode(external));
}
