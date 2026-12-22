import hashlib
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile
import os
import shutil

def _which_dart():
    """PATH'teki dart Windows'ta dart.bat sarmalayıcısı olabilir; zaman aşımında
    sarmalayıcı öldürülse de asıl dart.exe yaşar. Doğrudan dart.exe'yi tercih et."""
    found = shutil.which('dart')
    if found and found.lower().endswith(('.bat', '.cmd')):
        exe = os.path.join(os.path.dirname(found), 'cache', 'dart-sdk', 'bin', 'dart.exe')
        if os.path.isfile(exe):
            return exe
    return found



ROOT = Path(__file__).resolve().parent
DART = Path((os.environ.get('DART_BIN') or _which_dart() or 'dart'))
FILES = ("main.dart", "check.dart", "BILESENLER.json", "BAKIM.md")


def run(directory, *args):
    return subprocess.run(
        [str(DART), *args], cwd=directory, check=True,
        capture_output=True, text=True, encoding="utf-8", timeout=30,
    )


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    run(ROOT, "analyze", "--fatal-infos", ".")
    run(ROOT, "format", "--output=none", "--set-exit-if-changed", "main.dart", "check.dart")
    if run(ROOT, "check.dart").stdout.strip() != "Paket okuma kuralı doğrulandı.":
        raise RuntimeError("CI testi doğrulanamadı.")
    version = run(ROOT, "--version")
    versions = {"dart": (version.stdout or version.stderr).strip(), "python": sys.version.split()[0]}
    inventory = json.loads((ROOT / "BILESENLER.json").read_text(encoding="utf-8"))
    if inventory["application"]["license"] != "NOASSERTION":
        raise RuntimeError("Lisans kararının ayrıca incelenmesi gerekir.")
    with TemporaryDirectory(prefix="chainlens-package-") as temp:
        folder = Path(temp)
        archive = folder / "chainlens.zip"
        expected = {name: digest((ROOT / name).read_bytes()) for name in FILES}
        manifest = {"sha256": expected, "toolVersions": versions}
        with ZipFile(archive, "w") as package:
            for name in FILES:
                package.write(ROOT / name, name)
            package.writestr("manifest.json", json.dumps(manifest))
        target = folder / "unpacked"
        target.mkdir()
        with ZipFile(archive) as package:
            if sorted(package.namelist()) != sorted([*FILES, "manifest.json"]):
                raise RuntimeError("Paket dosya kümesi uyuşmadı.")
            actual = json.loads(package.read("manifest.json"))
            if actual != manifest:
                raise RuntimeError("Paket manifesti uyuşmadı.")
            for name, expected_digest in actual["sha256"].items():
                data = package.read(name)
                if digest(data) != expected_digest:
                    raise RuntimeError("Paket özeti uyuşmadı.")
                (target / name).write_bytes(data)
        if run(target, "main.dart").stdout.strip() != "Yerel blok hazır.":
            raise RuntimeError("Paketten çalıştırma başarısız.")
    print("CI komutları, SHA-256 manifesti ve temiz paket koşumu doğrulandı.")


if __name__ == "__main__":
    main()
