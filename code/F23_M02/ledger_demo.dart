class LabelLedger {
  LabelLedger(List<String> labels) : _labels = List<String>.from(labels);

  final List<String> _labels;

  List<String> leakyLabels() => _labels;

  List<String> safeLabels() => List<String>.unmodifiable(_labels);
}

void main() {
  final ledger = LabelLedger(['yerel-1', 'yerel-2']);

  final leaked = ledger.leakyLabels();
  leaked.add('yerel-sizan');
  print('Sızan değişiklik sonrası: ${ledger.leakyLabels()}');

  final safe = ledger.safeLabels();
  try {
    safe.add('yerel-3');
  } on UnsupportedError {
    print('Değişmez görünüm değişikliğe izin vermedi.');
  }
}
