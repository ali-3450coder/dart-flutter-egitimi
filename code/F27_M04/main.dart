typedef Evidence = ({
  bool networkVerified,
  bool storageMatched,
  bool readAllowed,
  bool citedSourceVisible,
});

String decide(Evidence evidence) {
  if (!evidence.networkVerified) return 'ağ uyuşmazlığı';
  if (!evidence.storageMatched) return 'kayıt uyuşmazlığı';
  if (!evidence.readAllowed) return 'okuma reddedildi';
  if (!evidence.citedSourceVisible) return 'açıklama gösterilmez';
  return 'kaynaklı açıklama gösterilebilir';
}

void main() {
  print(
    decide((
      networkVerified: true,
      storageMatched: true,
      readAllowed: true,
      citedSourceVisible: false,
    )),
  );
}
