import os
from pathlib import Path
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



HERE = Path(__file__).resolve().parent
CLIENT = HERE / "client"
SERVER = HERE / "server"
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
if Path(DART).suffix.lower() in ('.bat', '.cmd'):
    # Backend Popen.terminate() bir .bat sarmalayıcıyı değil gerçek dart.exe'yi
    # kapatmalı; aynı SDK içindeki doğrudan çalıştırılabiliri tercih et.
    _direct = Path(DART).parent / 'cache/dart-sdk/bin/dart.exe'
    if _direct.is_file():
        DART = str(_direct)
FLUTTER = (os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter')


def run_flutter(env, *arguments):
    subprocess.run([FLUTTER, *arguments], cwd=CLIENT, env=env, check=True, timeout=120)


def main():
    env = dict(os.environ, CI="true", FLUTTER_SUPPRESS_ANALYTICS="true", DART_SUPPRESS_ANALYTICS="true")
    parts = [part for part in env.get("PATH", "").split(os.pathsep)
             if "powershell" not in part.lower() and "windowsapps" not in part.lower()]
    env["PATH"] = os.path.join(os.environ.get('SystemRoot', ''), 'System32', 'WindowsPowerShell', 'v1.0') + os.pathsep + os.pathsep.join(parts)
    mode = sys.argv[1]
    if mode == "pubget":
        run_flutter(env, "pub", "get", "--offline")
        return
    if mode == "analyze":
        run_flutter(env, "analyze", "--no-pub", "--fatal-infos")
        return
    if mode != "e2e":
        raise ValueError("Tanımsız kalite komutu.")
    backend = subprocess.Popen(
        [DART, "main.dart"], cwd=SERVER, env=env,
        stdout=subprocess.PIPE, stderr=subprocess.PIPE,
        text=True, encoding="utf-8",
    )
    try:
        ready = backend.stdout.readline().split()
        if len(ready) != 2 or ready[0] != "READY":
            raise RuntimeError("Dart sunucusu açılmadı.")
        env["F24_HEALTH_PORT"] = ready[1]
        run_flutter(env, "test", "--no-pub", "--reporter=expanded")
    finally:
        if backend.poll() is None:
            backend.terminate()
        stdout, stderr = backend.communicate(timeout=10)
    if stdout.splitlines() != ["status=200 id=demo-1", "status=400 id=invalid"] or stderr:
        raise RuntimeError(f"Sunucu kayıtları uyuşmadı. {stdout!r} {stderr!r}")
    print("Yerel Dart HTTP ve Flutter istemci testi doğrulandı.")


if __name__ == "__main__":
    main()
