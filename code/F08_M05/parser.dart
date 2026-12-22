import 'request.dart';

class UsageError implements Exception {
  const UsageError();
}

AnalyzeRequest? parseArgs(List<String> args) {
  if (args.length == 1 && args[0] == '--help') return null;
  String? input;
  String? level;
  for (var index = 0; index < args.length; index += 2) {
    final option = args[index];
    if (option != '--input' && option != '--level') throw const UsageError();
    if (index + 1 >= args.length) throw const UsageError();
    final value = args[index + 1];
    if (value.isEmpty || value.startsWith('--')) throw const UsageError();
    if (option == '--input') {
      if (input != null || value == '-') throw const UsageError();
      input = value;
    } else {
      if (level != null) throw const UsageError();
      if (value != 'info' && value != 'warning' && value != 'error') {
        throw const UsageError();
      }
      level = value;
    }
  }
  if (input == null) throw const UsageError();
  return AnalyzeRequest(input: input, level: level);
}
