import 'main.dart';

class TrainingModel implements TextModel {
  @override
  String reply(String prompt) {
    if (prompt == 'özet') return 'kısa metin';
    if (prompt == 'selam') return 'merhaba';
    throw ArgumentError('Senaryo tanımsız.');
  }
}
