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



APP = Path(__file__).resolve().parent / "app"
FLUTTER = (os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter')
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
if Path(DART).suffix.lower() in ('.bat', '.cmd'):
    # Backend Popen.terminate() bir .bat sarmalayıcıyı değil gerçek dart.exe'yi
    # kapatmalı; aynı SDK içindeki doğrudan çalıştırılabiliri tercih et.
    _direct = Path(DART).parent / 'cache/dart-sdk/bin/dart.exe'
    if _direct.is_file():
        DART = str(_direct)


def main():
    env = dict(os.environ, CI="true", FLUTTER_SUPPRESS_ANALYTICS="true",
               DART_SUPPRESS_ANALYTICS="true")
    parts = [part for part in env.get("PATH", "").split(os.pathsep)
             if "powershell" not in part.lower() and "windowsapps" not in part.lower()]
    env["PATH"] = os.path.join(os.environ.get('SystemRoot', ''), 'System32', 'WindowsPowerShell', 'v1.0') + os.pathsep + os.pathsep.join(parts)
    mode = sys.argv[1]
    commands = {
        "pubget": ["pub", "get", "--offline"],
        "analyze": ["analyze", "--no-pub", "--fatal-infos"],
        "test": ["test", "--no-pub", "--reporter=expanded"],
    }
    command = commands[mode]
    if mode != "test":
        subprocess.run([FLUTTER, *command], cwd=APP, env=env, check=True, timeout=120)
        return
    backend = subprocess.Popen([DART, "bin/server.dart"], cwd=APP, env=env,
                               text=True, encoding="utf-8",
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    try:
        ready = backend.stdout.readline().split()
        if len(ready) != 2 or ready[0] != "READY":
            raise RuntimeError("Yerel servis açılmadı.")
        env["SENTINEL_PORT"] = ready[1]
        subprocess.run([FLUTTER, *command], cwd=APP, env=env, check=True, timeout=120)
    finally:
        if backend.poll() is None:
            backend.terminate()
        stdout, stderr = backend.communicate(timeout=8)
    if stderr or stdout.splitlines() != [
        "event_read status=403", "event_read status=503",
        "event_read status=200", "event_read status=200",
    ]:
        raise RuntimeError(f"Kayıt matrisi uyuşmadı: {stdout!r} {stderr!r}")
    print("Sentinel yerel HTTP ve Flutter matrisi doğrulandı.")


if __name__ == "__main__":
    main()
