class ModelProxy {
  ModelProxy(this._serverSecret, this._provider);

  final String _serverSecret;
  final String Function(String, String) _provider;

  String reply({required bool authenticated, required String prompt}) {
    if (!authenticated) return 'İstek reddedildi.';
    if (prompt.trim().isEmpty) return 'İstem gerekli.';
    try {
      final text = _provider(prompt, _serverSecret);
      if (text.contains(_serverSecret)) return 'Yanıt kullanılamıyor.';
      return text;
    } on StateError {
      return 'Yanıt kullanılamıyor.';
    }
  }
}

void main() {
  final proxy = ModelProxy('sentetik-sir', (prompt, _) => 'Taslak: $prompt');
  print(proxy.reply(authenticated: true, prompt: 'Özet'));
}
