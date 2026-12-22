import 'main.dart';

bool rejects(Map<String, Object?> row) {
  try {
    parseSummary(row);
    return false;
  } on FormatException {
    return true;
  }
}

void main() {
  const valid = {'id': 'a', 'source': 'service', 'level': 'warning'};
  if (parseSummary(valid) != (id: 'a', source: 'service', level: 'warning') ||
      !rejects({...valid, 'id': ' '}) ||
      !rejects({...valid, 'id': 'x' * 41}) ||
      !rejects({...valid, 'source': 3}) ||
      !rejects({...valid, 'level': 'unknown'})) {
    throw StateError('Olay sözleşmesi uyuşmadı.');
  }
  print('Olay sınırı doğrulandı.');
}
