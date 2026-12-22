"""F20_M01 için üretilen JavaScript çıktısını Node.js ile çalıştırır."""

from pathlib import Path
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[2]
relative, = sys.argv[1:]
if relative not in {"code/F20_M01", "exercises/F20_M01", "cozumler/F20_M01"}:
    raise ValueError("Kapsam dışı proje")

result = subprocess.run(
    ["node", "build/main.js"], cwd=ROOT / relative, timeout=30, check=False
)
sys.exit(result.returncode)
