import 'main.dart';

bool rejects(Map<String, String> form) {
  try {
    modelInput(form);
    return false;
  } on ArgumentError {
    return true;
  }
}

void main() {
  final payload = modelInput({
    'topic': ' Ağ ',
    'email': 'saha-a',
    'unknown': 'saha-b',
  });
  final mixed = score({'a': true, 'b': false});
  final empty = score({});
  if (payload.length != 1 ||
      payload['topic'] != 'Ağ' ||
      !rejects({}) ||
      !rejects({'topic': ' '}) ||
      mixed.passed != 1 ||
      mixed.total != 2 ||
      empty.passed != 0 ||
      empty.total != 0) {
    throw StateError('Veri veya ölçüm sözleşmesi uyuşmadı.');
  }
  print('Yerel veri ve ölçüm sözleşmesi doğrulandı.');
}
