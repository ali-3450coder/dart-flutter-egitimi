import os
from pathlib import Path
import subprocess
import sys
import shutil


commands = {
    "pubget": ["pub", "get", "--offline"],
    "analyze": ["analyze", "--no-pub", "--fatal-infos"],
    "test": ["test", "--no-pub", "--reporter=expanded"],
}
env = dict(os.environ, CI="true", FLUTTER_SUPPRESS_ANALYTICS="true", DART_SUPPRESS_ANALYTICS="true")
parts = [part for part in env.get("PATH", "").split(os.pathsep)
         if "powershell" not in part.lower() and "windowsapps" not in part.lower()]
env["PATH"] = os.path.join(os.environ.get('SystemRoot', ''), 'System32', 'WindowsPowerShell', 'v1.0') + os.pathsep + os.pathsep.join(parts)
result = subprocess.run(
    [(os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter'), *commands[sys.argv[1]]],
    cwd=Path(__file__).resolve().parent / "app",
    env=env,
    timeout=180,
)
raise SystemExit(result.returncode)
