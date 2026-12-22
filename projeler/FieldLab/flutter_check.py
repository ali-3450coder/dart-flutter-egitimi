import os
from pathlib import Path
import shutil
import subprocess
import sys


commands = {
    "pubget": ["pub", "get", "--offline"],
    "analyze": ["analyze", "--no-pub", "--fatal-infos"],
    "test": ["test", "--no-pub", "--reporter=expanded"],
}
if len(sys.argv) != 2 or sys.argv[1] not in commands:
    raise SystemExit("Kullanım: python -B flutter_check.py pubget|analyze|test")

# Önce açık seçim (FLUTTER_BIN), sonra PATH.
selected = os.environ.get("FLUTTER_BIN")
flutter = selected or shutil.which("flutter")
if not flutter or not Path(flutter).is_file():
    raise SystemExit("Flutter bulunamadı. FLUTTER_BIN ile çalıştırılabilir tam yolunu belirt.")

env = dict(os.environ, CI="true", FLUTTER_SUPPRESS_ANALYTICS="true", DART_SUPPRESS_ANALYTICS="true")
parts = [part for part in env.get("PATH", "").split(os.pathsep)
         if "powershell" not in part.lower() and "windowsapps" not in part.lower()]
env["PATH"] = os.path.join(os.environ.get('SystemRoot', ''), 'System32', 'WindowsPowerShell', 'v1.0') + os.pathsep + os.pathsep.join(parts)
result = subprocess.run(
    [flutter, *commands[sys.argv[1]]],
    cwd=Path(__file__).resolve().parent / "app",
    env=env,
    timeout=180,
)
raise SystemExit(result.returncode)
