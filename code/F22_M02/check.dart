import 'main.dart';

class RecordingModel implements TextModel {
  String? received;

  @override
  String reply(String prompt) {
    received = prompt;
    return 'yerel';
  }
}

void main() {
  final model = RecordingModel();
  if (statusMessage(model) != 'Model: yerel' || model.received != 'durum') {
    throw StateError('İstemci yönlendirmesi yanlış.');
  }
  print('İstemci sözleşmesi geçti.');
}
