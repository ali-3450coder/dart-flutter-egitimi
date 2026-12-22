class EchoRequest {
  final String word;
  final int repeat;

  const EchoRequest({required this.word, required this.repeat});
}

class EchoUsageError implements Exception {
  const EchoUsageError();
}

EchoRequest? parseEcho(List<String> args) {
  // Öğrenci kopyasında grameri uygula; null yalnız tek --help olmalıdır.
  return null;
}
