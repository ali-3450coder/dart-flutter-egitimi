"""F17_M01 doğrulamasını proje ve alt süreç ortamıyla sınırla."""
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
allowed = {
    "code/F17_M01/gradle_lab",
    "exercises/F17_M01",
    "cozumler/F17_M01",
}
if relative not in allowed:
    raise ValueError("Kapsam dışı proje")
project = root / relative
env = dict(
    os.environ,
    CI="true",
    FLUTTER_SUPPRESS_ANALYTICS="true",
    DART_SUPPRESS_ANALYTICS="true",
)
parts = [
    part
    for part in env.get("PATH", "").split(os.pathsep)
    if "powershell" not in part.lower() and "windowsapps" not in part.lower()
]
env["PATH"] = os.path.join(os.environ.get('SystemRoot', ''), 'System32', 'WindowsPowerShell', 'v1.0') + os.pathsep + os.pathsep.join(parts)
jbr = Path(env.get("F17M01_JAVA_HOME") or env.get("JAVA_HOME", ""))
if (jbr / "bin/java.exe").is_file():
    env["JAVA_HOME"] = str(jbr)

commands = {
    "pubget": ["pub", "get", "--offline"],
    "test": ["test", "--no-pub", "--reporter=expanded"],
    "builddebug": ["build", "apk", "--debug", "--target-platform=android-x64", "--no-pub"],
    "analyze": ["analyze", "--no-pub", "--fatal-infos"],
    "format": ["format", "--output=none", "--set-exit-if-changed", "lib", "test"],
}
gradle_modes = {
    "gradleversion": ["--version"],
    "manifest": ["--offline", "--console=plain", ":app:processDebugMainManifest"],
}
if mode in gradle_modes:
    project /= "android"
    command = [str(project / "gradlew.bat"), *gradle_modes[mode]]
elif mode == "format":
    command = [(os.environ.get('DART_BIN') or _which_dart() or 'dart'), *commands[mode]]
else:
    command = [(os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter'), *commands[mode]]

result = subprocess.run(
    command,
    cwd=project,
    env=env,
    text=True,
    encoding="utf-8",
    errors="replace",
    timeout=840,
    capture_output=True,
)
print(result.stdout, end="")
print(result.stderr, end="", file=sys.stderr)
print(f"ANDROID_LAB {mode}: {relative}; exit={result.returncode}")
sys.exit(result.returncode)
