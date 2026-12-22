class EchoRequest {
  final String word;
  final int repeat;

  const EchoRequest({required this.word, required this.repeat});
}

class EchoUsageError implements Exception {
  const EchoUsageError();
}

EchoRequest? parseEcho(List<String> args) {
  if (args.length == 1 && args[0] == '--help') return null;
  String? word;
  String? repeat;
  for (var index = 0; index < args.length; index += 2) {
    final option = args[index];
    if (option != '--word' && option != '--repeat')
      throw const EchoUsageError();
    if (index + 1 >= args.length) throw const EchoUsageError();
    final value = args[index + 1];
    if (value.isEmpty || value.startsWith('--')) throw const EchoUsageError();
    if (option == '--word') {
      if (word != null || value.contains('\n') || value.contains('\r')) {
        throw const EchoUsageError();
      }
      word = value;
    } else {
      if (repeat != null || (value != '1' && value != '2' && value != '3')) {
        throw const EchoUsageError();
      }
      repeat = value;
    }
  }
  if (word == null) throw const EchoUsageError();
  return EchoRequest(
    word: word,
    repeat: repeat == null ? 1 : int.parse(repeat),
  );
}
