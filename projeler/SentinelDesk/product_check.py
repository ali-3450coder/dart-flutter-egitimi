"""Ürün koşum yardımcısı; global araç/ayar değiştirmez, PATH veya açık env kullanır."""
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parent


def tool(name, variable):
    candidate = os.environ.get(variable) or shutil.which(name)
    if not candidate:
        raise SystemExit(f"Missing {name}; set {variable} to an existing executable")
    return str(Path(candidate).resolve())


def main(mode):
    env = dict(os.environ, CI="true", DART_SUPPRESS_ANALYTICS="true",
               FLUTTER_SUPPRESS_ANALYTICS="true", PYTHONDONTWRITEBYTECODE="1")
    dart = tool("dart", "DART_BIN")
    # Windows wrapper yerine mevcut SDK içindeki doğrudan executable; kurulum yok.
    if Path(dart).suffix.lower() in (".bat", ".cmd"):
        direct = Path(dart).parent / "cache/dart-sdk/bin/dart.exe"
        if direct.is_file():
            dart = str(direct)
    env["DART_BIN"] = dart
    env["PYTHON_BIN"] = os.environ.get("PYTHON_BIN", sys.executable)
    if os.name == "nt":
        parts = [p for p in env.get("PATH", "").split(os.pathsep)
                 if "powershell" not in p.lower() and "windowsapps" not in p.lower()]
        env["PATH"] = str(Path(os.environ.get("SystemRoot", "")) / "System32/WindowsPowerShell/v1.0") + os.pathsep + os.pathsep.join(parts)
    if mode == "python":
        argv = [env["PYTHON_BIN"], "-X", "utf8", "-B", "-m", "unittest", "discover", "-s", str(ROOT)]
        cwd = ROOT.parents[1]
    elif mode == "backend":
        argv = [dart, "analyze", "--fatal-infos", str(ROOT / "backend.dart")]
        cwd = ROOT
    elif mode == "format":
        argv = [dart, "format", "--output=none", "--set-exit-if-changed", str(ROOT / "backend.dart"), str(ROOT / "app/lib"), str(ROOT / "app/test")]
        cwd = ROOT
    else:
        flutter = tool("flutter", "FLUTTER_BIN")
        args = {"pubget": ["pub", "get", "--offline"],
                "analyze": ["analyze", "--no-pub", "--fatal-infos"],
                "test": ["test", "--no-pub", "--reporter=expanded"]}
        if mode not in args:
            raise SystemExit("Modes: pubget analyze test python backend format")
        argv = [flutter, *args[mode]]
        cwd = ROOT / "app"
    return subprocess.run(argv, cwd=cwd, env=env, timeout=180).returncode


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1]))
