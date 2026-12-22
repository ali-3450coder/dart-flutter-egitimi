"""Gerçek tanılar, biçim önizlemesi ve örnek çıktı kontrolleri."""
from pathlib import Path
import hashlib
import json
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
BASE = Path(__file__).resolve().parent
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV = {**os.environ, "CI": "true", "DART_SUPPRESS_ANALYTICS": "true"}

def invoke(args):
    return subprocess.run([DART, *args], cwd=BASE, capture_output=True, text=True, encoding="utf-8", timeout=30, env=ENV)

mode = sys.argv[1]
if mode == "diagnostics":
    bad = invoke(["analyze", "--fatal-infos", "error/undefined_function.dart"])
    if bad.returncode != 3 or "undefined_function" not in bad.stdout + bad.stderr:
        raise RuntimeError(repr((bad.returncode, bad.stdout, bad.stderr)))
    print("analyze_exit=" + str(bad.returncode))
    print(bad.stdout + bad.stderr, end="")
    fixed = invoke(["run", "app/main.dart"])
    if fixed.returncode != 0 or fixed.stdout != "Ilk adim\nIkinci adim\n":
        raise RuntimeError("Corrected program failed")
    print("PASS: unknown function diagnosed; corrected print verified")
elif mode == "format-preview":
    source = BASE / "error/unformatted.dart"
    before = source.read_bytes()
    formatted = invoke(["format", "--output=show", "--set-exit-if-changed", "error/unformatted.dart"])
    if formatted.returncode != 1 or source.read_bytes() != before or "void main() {\n" not in formatted.stdout:
        raise RuntimeError(repr((formatted.returncode, formatted.stdout, formatted.stderr)))
    original = invoke(["run", "error/unformatted.dart"])
    if original.returncode != 0 or original.stdout != "Ilk adim\nIkinci adim\n":
        raise RuntimeError("Unformatted valid program behaved incorrectly")
    print("format_exit=" + str(formatted.returncode))
    print(formatted.stdout, end="")
    print("PASS: formatting preview preserves file; unformatted valid source runs")
elif mode == "behavior":
    for relative, expected in [("app/main.dart", "Ilk adim\nIkinci adim\n"), ("../../exercises/F00_M04/main.dart", "Hazirlik\nCalisma\nBitis\n"), ("../../cozumler/F00_M04/main.dart", "Hazirlik\nCalisma\nBitis\n")]:
        result = invoke(["run", relative])
        if result.returncode != 0 or result.stdout != expected or result.stderr:
            raise RuntimeError(repr((relative, result.returncode, result.stdout, result.stderr)))
    print("PASS: main, starter, solution outputs")
else:
    raise ValueError("Unknown mode")
