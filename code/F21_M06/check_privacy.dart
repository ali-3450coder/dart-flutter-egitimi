import 'dart:convert';
import 'dart:io';

/// check_privacy.py ile aynı denetim: emit_events'i alt süreç olarak
/// çalıştır, her satırı JSON olarak oku ve sabit beklenen kayıtla
/// karşılaştır. Fazladan alan veya satır eşleşmeyi bozar; stderr boş olmalı.
const expected = [
  {'event': 'document_read', 'outcome': 'allowed'},
  {'event': 'document_read', 'outcome': 'denied'},
];

void main() {
  final result = Process.runSync('dart', ['emit_events.dart']);
  final stdoutText = result.stdout as String;
  final stderrText = result.stderr as String;

  final lines = stdoutText
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
  final records = lines
      .map((line) => jsonDecode(line) as Map<String, dynamic>)
      .toList();

  var recordsMatch = records.length == expected.length;
  if (recordsMatch) {
    for (var i = 0; i < records.length; i++) {
      if (records[i]['event'] != expected[i]['event'] ||
          records[i]['outcome'] != expected[i]['outcome'] ||
          records[i].length != expected[i].length) {
        recordsMatch = false;
        break;
      }
    }
  }

  if (!recordsMatch || stderrText.trim().isNotEmpty || result.exitCode != 0) {
    stderr.writeln('Yayımlanan olay kümesi beklenenle eşleşmedi.');
    exit(1);
  }
  print('LOG_FIELDS_AND_VALUES_VERIFIED');
}
