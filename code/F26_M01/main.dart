typedef EventSummary = ({String id, String source, String level});

EventSummary parseSummary(Map<String, Object?> row) {
  final id = row['id'];
  final source = row['source'];
  final level = row['level'];
  if (id is! String || id.trim().isEmpty || id.length > 40) {
    throw const FormatException('Olay kimliği geçersiz.');
  }
  if (source is! String || !{'service', 'worker'}.contains(source)) {
    throw const FormatException('Olay kaynağı geçersiz.');
  }
  if (level is! String || !{'info', 'warning'}.contains(level)) {
    throw const FormatException('Olay seviyesi geçersiz.');
  }
  return (id: id, source: source, level: level);
}

void main() {
  final row = parseSummary({
    'id': 'demo-1',
    'source': 'worker',
    'level': 'info',
    'internalNote': 'Sentetik bakım kaydı',
  });
  print('${row.id} | ${row.source} | ${row.level}');
}
