from pathlib import Path
import os
import re
import shutil

root = Path(__file__).resolve().parent
# Dart'ın kendi çözümlemesiyle aynı sıra: açık PUB_CACHE, yoksa Windows varsayılanı
# (%LOCALAPPDATA%\Pub\Cache).
source = Path(os.environ.get('PUB_CACHE') or (os.path.join(os.environ.get('LOCALAPPDATA') or str(Path.home()), 'Pub', 'Cache')))
# dart_local.py'nin seçtiği proje-yerel cache ile aynı ad: .pub-cache (F05_M09'daki
# .dart_tool/pub_cache DEĞİL — bu modülün kendi izolasyon sözleşmesi farklı).
target = root / '.pub-cache'
versions = source / 'hosted/pub.dev'
require = {'sqlite3'}
seen = set()
while require - seen:
    name = sorted(require - seen)[0]
    seen.add(name)
    candidates = [p for p in versions.glob(name + '-*') if re.match(r'^name:\s*' + re.escape(name) + r'\s*$', (p / 'pubspec.yaml').read_text(encoding='utf-8'), re.M)]
    if not candidates:
        raise RuntimeError('Cache paketi eksik: ' + name)
    for package in candidates:
        text = (package / 'pubspec.yaml').read_text(encoding='utf-8')
        match = re.search(r'^dependencies:\s*\n((?:[ \t].*\n|\n)*)', text, re.M)
        if match:
            require.update(re.findall(r'^  (\w+):', match[1], re.M))
        destination = target / 'hosted/pub.dev' / package.name
        if not destination.exists():
            shutil.copytree(package, destination)
        hash_source = source / 'hosted-hashes/pub.dev' / (package.name + '.sha256')
        if hash_source.exists():
            hash_target = target / 'hosted-hashes/pub.dev' / hash_source.name
            hash_target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(hash_source, hash_target)
print('Yerel cache kopyası hazır; paket adları: ' + str(len(seen)))
