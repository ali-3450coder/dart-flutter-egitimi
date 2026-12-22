import shutil
import os
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory

OPENSSL = os.environ.get('OPENSSL_BIN') or shutil.which('openssl') or 'openssl'


def openssl(cwd, *arguments):
    return run([OPENSSL, *arguments], cwd=cwd, capture_output=True)


with TemporaryDirectory(prefix="offline-sign-") as work:
    base = Path(work)
    message = base / "intent.txt"
    message.write_bytes(b"test-a|yerel-hedef|2")
    for args in [
        ("genpkey", "-algorithm", "ED25519", "-out", "local.pem"),
        ("pkey", "-in", "local.pem", "-pubout", "-out", "public.pem"),
        ("pkeyutl", "-sign", "-rawin", "-inkey", "local.pem",
         "-in", "intent.txt", "-out", "signature.bin"),
    ]:
        openssl(work, *args).check_returncode()
    verify = ("pkeyutl", "-verify", "-rawin", "-pubin", "-inkey", "public.pem",
              "-in", "intent.txt", "-sigfile", "signature.bin")
    openssl(work, *verify).check_returncode()
    message.write_bytes(b"test-a|yerel-hedef|3")
    modified = openssl(work, *verify)
    if modified.returncode != 1 or b"Signature Verification Failure" not in modified.stdout:
        raise RuntimeError("Değiştirilmiş mesaj için doğrulama reddi alınmadı.")

print("Özgün mesaj kabul edildi; değişen mesaj reddedildi.")
