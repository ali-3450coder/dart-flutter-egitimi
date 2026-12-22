"""Byte-exact Windows pipe tests for UTF-8 input and output."""
from pathlib import Path
import os
import subprocess
import sys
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


sys.stdout.reconfigure(encoding="utf-8", errors="replace")
sys.stderr.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parents[2]
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV = {**os.environ, "CI": "true", "DART_SUPPRESS_ANALYTICS": "true"}

def invoke(relative, data):
    return subprocess.run([DART, "run", str(ROOT / relative)], cwd=ROOT / "code/F00_M05/app", input=data, capture_output=True, timeout=30, env=ENV)

mode = sys.argv[1]
if mode == "behavior":
    for text in ("İstanbul ığüşöç İĞÜŞÖÇ 🌍", "  boşluk korunur  ", "son satır"):
        for ending in ("\n", "\r\n", ""):
            expected = ("Metin: " + text + "\n").encode("utf-8")
            for source in ("code/F00_M05/app/main.dart", "exercises/F00_M05/main.dart"):
                result = invoke(source, (text + ending).encode("utf-8"))
                if result.returncode != 0 or result.stdout != expected or result.stderr:
                    raise RuntimeError(repr((source, text, ending, result.returncode, result.stdout, result.stderr)))
    result = invoke("cozumler/F00_M05/main.dart", "İzmir\nÇeşme\n".encode("utf-8"))
    if result.returncode != 0 or result.stdout != "Şehir: İzmir\nİlçe: Çeşme\n".encode("utf-8") or result.stderr:
        raise RuntimeError(repr((result.returncode, result.stdout, result.stderr)))
    print("PASS: 19 UTF-8 cases; Turkish, emoji, spaces, LF/CRLF/EOF; two-line solution")
elif mode == "risk":
    for data, expected in ((b"\n", "Metin: \n"), (b"", "Metin: null\n")):
        result = invoke("code/F00_M05/app/main.dart", data)
        if result.returncode != 0 or result.stdout != expected.encode("utf-8") or result.stderr:
            raise RuntimeError(repr((result.returncode, result.stdout, result.stderr)))
        print("Girdi: bos satir" if data else "Girdi: EOF (hic bayt yok)")
        print("stdout-baslangic")
        print(result.stdout.decode("utf-8"), end="")
        print("stdout-bitis")
    print("PASS: empty line and EOF are distinct; no null crash")
    for relative, data in (("code/F00_M05/error/ascii_input.dart", "İzmir\n".encode("utf-8")), ("code/F00_M05/app/main.dart", b"\xff\n")):
        result = invoke(relative, data)
        error = result.stderr.decode("utf-8")
        if result.returncode != 255 or "FormatException" not in error or result.stdout != b"Metin: ":
            raise RuntimeError(repr((result.returncode, result.stdout, result.stderr)))
        print("source=" + relative + " exit=" + str(result.returncode))
        print(error.splitlines()[0])
        print(error.splitlines()[1])
    print("PASS: wrong ASCII decoding and malformed UTF-8 fail explicitly")
    # Kontrollü negatif fixture: "İzmir" sözcüğünün eski Windows kod sayfalarıyla
    # (cp1254, cp857) kodlanmış baytları. Gerçek klavye girdisi DEĞİLDİR — terminal
    # kod sayfası UTF-8 (chcp 65001) olmadan bu baytlar üretilebilir; program UTF-8
    # beklediği için beklenen davranış reddir, çökmenin sebebi gelen baytın kodlaması.
    for codepage, data, diagnosis in (
        ("cp1254", "İzmir".encode("cp1254") + b"\n", "FormatException: Missing extension byte (at offset 1)"),
        ("cp857", "İzmir".encode("cp857") + b"\n", "FormatException: Unexpected extension byte (at offset 0)"),
    ):
        result = invoke("code/F00_M05/app/main.dart", data)
        error = result.stderr.decode("utf-8")
        if result.returncode != 255 or error.splitlines()[1] != diagnosis or result.stdout != b"Metin: ":
            raise RuntimeError(repr((codepage, result.returncode, result.stdout, result.stderr)))
        print("fixture=" + codepage + " exit=" + str(result.returncode))
        print(diagnosis)
    print("PASS: cp1254/cp857 'İzmir' bytes rejected with the expected diagnosis — beklenen ret, çökme değil")
else:
    raise ValueError("Unknown mode")
