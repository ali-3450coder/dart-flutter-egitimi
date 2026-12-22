// Öğretim modeli: bu etiketler Flutter API'si veya çalışan renderer değildir.
String ownerOf(String task) {
  const owners = {
    'business-rule': 'app',
    'layout-policy': 'framework',
    'rasterize-scene': 'engine',
    'connect-input': 'embedder',
    'grant-permission': 'os',
  };
  return owners[task] ?? 'unknown';
}
