"""F18_M06 başlangıç ve çözüm HTTP testlerini ham çıkış koduyla çalıştırır."""

from pathlib import Path
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[2]
relative, = sys.argv[1:]
if relative not in {"exercises/F18_M06", "cozumler/F18_M06"}:
    raise ValueError("Kapsam dışı proje")
result = subprocess.run(["node", "--test", "host.test.cjs"], cwd=ROOT / relative,
                        timeout=80, check=False)
sys.exit(result.returncode)
