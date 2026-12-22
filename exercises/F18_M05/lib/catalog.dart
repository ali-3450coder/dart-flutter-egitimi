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
      // Ağ hatasında kayıtlı başlığı kullanacak davranışı burada tamamla.
      return 'Veri yok';
    }

    try {
      write(fresh);
    } catch (_) {
      return 'Sunucu: $fresh (yerel kayıt başarısız)';
    }
    return 'Sunucu: $fresh';
  }
}
