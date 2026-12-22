"""Offline package checks. Temporary copies stay under this module."""
from pathlib import Path
import os
import shutil
import subprocess
import sys
import tempfile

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
WORK = (BASE / ".test-work").resolve()
if not WORK.is_relative_to(ROOT):
    raise RuntimeError("Scratch path outside workspace")
WORK.mkdir(exist_ok=True)
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV = {**os.environ, "CI": "true", "DART_SUPPRESS_ANALYTICS": "true"}

def invoke(args, cwd):
    return subprocess.run([DART, *args], cwd=cwd, capture_output=True, text=True, encoding="utf-8", timeout=30, env=ENV)

def require_success(result):
    if result.returncode != 0 or result.stderr:
        raise RuntimeError(repr((result.returncode, result.stdout, result.stderr)))

mode = sys.argv[1]
if mode == "prepare":
    for relative in ("code/F00_M06/app", "exercises/F00_M06", "cozumler/F00_M06"):
        result = invoke(["pub", "get", "--offline"], ROOT / relative)
        require_success(result)
        print(relative)
        print(result.stdout, end="")
elif mode == "behavior":
    for relative, expected in (("code/F00_M06/app", "Paket çalışıyor.\n"), ("exercises/F00_M06", "Paket çalışıyor.\n"), ("cozumler/F00_M06", "Kaynaklar düzenli.\n")):
        package = ROOT / relative
        before = (package / "pubspec.lock").read_bytes()
        result = invoke(["pub", "get", "--offline", "--enforce-lockfile"], package)
        require_success(result)
        if before != (package / "pubspec.lock").read_bytes():
            raise RuntimeError("Lockfile changed")
        output = invoke(["run", "bin/main.dart"], package)
        require_success(output)
        if output.stdout != expected:
            raise RuntimeError(repr(output.stdout))
    print("PASS: three offline packages resolve with unchanged locks and expected output")
elif mode == "fresh":
    with tempfile.TemporaryDirectory(prefix="fresh-", dir=WORK) as name:
        target = Path(name).resolve()
        if target.parent != WORK:
            raise RuntimeError("Unexpected temporary target")
        source = BASE / "app"
        for entry in ("pubspec.yaml", "pubspec.lock", ".gitignore"):
            shutil.copy2(source / entry, target / entry)
        for directory in ("bin", "lib"):
            shutil.copytree(source / directory, target / directory)
        before = (target / "pubspec.lock").read_bytes()
        require_success(invoke(["pub", "get", "--offline", "--enforce-lockfile"], target))
        output = invoke(["run", "bin/main.dart"], target)
        require_success(output)
        if output.stdout != "Paket çalışıyor.\n" or before != (target / "pubspec.lock").read_bytes():
            raise RuntimeError("Fresh package reproduction differs")
        print("PASS: clean copy without .dart_tool resolves offline and runs with unchanged lock")
elif mode == "risk":
    with tempfile.TemporaryDirectory(prefix="bad-sdk-", dir=WORK) as name:
        target = Path(name).resolve()
        if target.parent != WORK:
            raise RuntimeError("Unexpected temporary target")
        shutil.copy2(BASE / "invalid_sdk/pubspec.yaml", target / "pubspec.yaml")
        result = invoke(["pub", "get", "--offline"], target)
        if result.returncode != 1 or "version solving failed" not in result.stdout + result.stderr:
            raise RuntimeError(repr((result.returncode, result.stdout, result.stderr)))
        print("exit=" + str(result.returncode))
        print(result.stdout + result.stderr, end="")
        if (target / "pubspec.lock").exists():
            raise RuntimeError("Failed solve produced a lockfile")
    print("PASS: incompatible SDK rejected without lockfile or SDK installation")
else:
    raise ValueError("Unknown mode")
