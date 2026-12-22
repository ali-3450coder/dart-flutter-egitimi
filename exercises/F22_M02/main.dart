abstract interface class TextModel {
  String reply(String prompt);
}

class FakeTextModel implements TextModel {
  @override
  String reply(String prompt) {
    if (prompt == 'durum') return 'hazır';
    throw ArgumentError('Senaryo tanımsız.');
  }
}

String statusMessage(TextModel model) {
  return 'Model: ${model.reply('durum')}';
}

void main() {
  print(statusMessage(FakeTextModel()));
}
