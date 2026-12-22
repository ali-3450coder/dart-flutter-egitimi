import 'request.dart';

// Bilerek hatalı: map yazımı tekrarlanan seçeneği sessizce ezer.
AnalyzeRequest wrongParse(List<String> args) {
  final values = <String, String>{};
  for (var index = 0; index + 1 < args.length; index += 2) {
    values[args[index]] = args[index + 1];
  }
  return AnalyzeRequest(input: values['--input'] ?? '');
}
