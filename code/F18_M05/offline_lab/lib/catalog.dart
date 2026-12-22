class Catalog {
  const Catalog({required this.fetch, required this.read, required this.write});

  final Future<String> Function() fetch;
  final String? Function() read;
  final void Function(String) write;

  Future<String> load() async {
    final String fresh;
    try {
      fresh = await fetch();
    } catch (_) {
      final cached = read();
      return cached == null ? 'Veri yok' : 'Saklanan: $cached';
    }

    try {
      write(fresh);
    } catch (_) {
      return 'Sunucu: $fresh (yerel kayıt başarısız)';
    }
    return 'Sunucu: $fresh';
  }
}
