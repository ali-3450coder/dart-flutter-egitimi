int readPort(Map<String, String> environment) {
  final text = environment['APP_PORT'];
  if (text == null) return 0;
  final port = int.tryParse(text, radix: 10);
  if (port == null || port < 0 || port > 65535) {
    throw const FormatException('APP_PORT geçersiz.');
  }
  return port;
}
