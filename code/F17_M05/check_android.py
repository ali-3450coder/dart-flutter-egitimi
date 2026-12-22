"""F17_M05 laboratuvar komutlarını bilinen proje dizinleriyle sınırlar."""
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


root = Path(__file__).resolve().parents[2]
mode, relative = sys.argv[1:]
if relative not in {"code/F17_M05/flavor_lab", "exercises/F17_M05", "cozumler/F17_M05"}:
    raise ValueError("Kapsam dışı proje")
env = dict(os.environ, CI="true", FLUTTER_SUPPRESS_ANALYTICS="true", DART_SUPPRESS_ANALYTICS="true")
parts = [
    part for part in env.get("PATH", "").split(os.pathsep)
    if "powershell" not in part.lower() and "windowsapps" not in part.lower()
]
env["PATH"] = os.path.join(os.environ.get('SystemRoot', ''), 'System32', 'WindowsPowerShell', 'v1.0') + os.pathsep + os.pathsep.join(parts)
jbr = Path(env.get("F17M05_JAVA_HOME") or env.get("JAVA_HOME", ""))
if (jbr / "bin/java.exe").is_file():
    env["JAVA_HOME"] = str(jbr)
flutter = (os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter')
dart = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
commands = {
    "pubget": [flutter, "pub", "get", "--offline"],
    "test": [flutter, "test", "--no-pub", "--reporter=expanded"],
    "labdebug": [flutter, "build", "apk", "--flavor", "lab", "--debug", "--target-platform=android-x64", "--no-pub"],
    "demodebug": [flutter, "build", "apk", "--flavor", "demo", "--debug", "--target-platform=android-x64", "--no-pub"],
    "demorelease": [flutter, "build", "apk", "--flavor", "demo", "--release", "--target-platform=android-x64", "--no-pub"],
    "analyze": [flutter, "analyze", "--no-pub", "--fatal-infos"],
    "format": [dart, "format", "--output=none", "--set-exit-if-changed", "lib", "test"],
}
result = subprocess.run(commands[mode], cwd=root / relative, env=env, capture_output=True, timeout=840)
print(result.stdout.decode("utf-8", errors="replace"), end="")
print(result.stderr.decode("utf-8", errors="replace"), end="", file=sys.stderr)
sys.exit(result.returncode)
