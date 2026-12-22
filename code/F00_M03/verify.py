"""Producer checks for first programs; no third-party packages."""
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


ROOT = Path(__file__).resolve().parents[2]
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV = {**os.environ, "CI": "true", "DART_SUPPRESS_ANALYTICS": "true"}

def invoke(relative):
    return subprocess.run([DART, "run", str(ROOT / relative)], cwd=ROOT / "code/F00_M03/app", capture_output=True, text=True, encoding="utf-8", timeout=30, env=ENV)

if sys.argv[1] == "behavior":
    cases = {
        "code/F00_M03/app/main.dart": "Merhaba Dart\nProgram bitti.\n",
        "exercises/F00_M03/main.dart": "Baslangic\n",
        "cozumler/F00_M03/main.dart": "Dart hazır.\nİlk değişiklik tamam.\n",
    }
    for relative, expected in cases.items():
        result = invoke(relative)
        if result.returncode != 0 or result.stdout != expected or result.stderr:
            raise RuntimeError(repr((relative, result.returncode, result.stdout, result.stderr)))
    print("PASS: main, starter, solution exact output; UTF-8 solution verified")
    if len(sys.argv) > 3 and sys.argv[2] == "--hedef":
        hedef = Path(sys.argv[3]) / "main.dart"
        if not hedef.is_file():
            print("HEDEF: " + str(hedef) + " bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur")
        else:
            try:
                result = subprocess.run([DART, "run", str(hedef.resolve())], cwd=ROOT / "code/F00_M03/app", capture_output=True, text=True, encoding="utf-8", timeout=30, env=ENV)
                print(result.stdout, end="")
                print(result.stderr, end="")
                print("exit=" + str(result.returncode))
                if result.returncode != 0 or result.stderr:
                    raise RuntimeError("derleme/calisma reddedildi")
                if result.stdout == "Dart hazır.\nİlk değişiklik tamam.\n":
                    print("HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti")
                else:
                    print("HEDEF RED: beklenen \"Dart hazır.\\nİlk değişiklik tamam.\\n\" cikisi, alinan cikti yukarida")
            except RuntimeError:
                print("HEDEF RED: main.dart derleme/calisma asamasinda reddedildi (yukarida)")
elif sys.argv[1] == "risk":
    result = invoke("code/F00_M03/error/missing_semicolon.dart")
    if result.returncode != 254 or "Expected" not in result.stderr or result.stdout != "":
        raise RuntimeError(repr((result.returncode, result.stdout, result.stderr)))
    print("exit=" + str(result.returncode))
    print(result.stderr, end="")
    fixed = invoke("code/F00_M03/app/main.dart")
    if fixed.returncode != 0 or fixed.stdout != "Merhaba Dart\nProgram bitti.\n":
        raise RuntimeError("Corrected source did not produce expected output")
    print("PASS: syntax error rejected; corrected source runs")
else:
    raise ValueError("Unknown mode")
