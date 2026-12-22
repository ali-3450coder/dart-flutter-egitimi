import 'main.dart';

class SequencedTextModel implements TextModel {
  SequencedTextModel(this._replies);

  final List<String> _replies;
  int _calls = 0;

  @override
  String reply(String prompt) {
    if (_calls >= _replies.length) {
      throw ArgumentError('Senaryo tükendi.');
    }
    final current = _replies[_calls];
    _calls++;
    return current;
  }
}

void main() {
  final model = SequencedTextModel(['hazır', 'meşgul']);
  print(statusMessage(model));
  print(statusMessage(model));
}
