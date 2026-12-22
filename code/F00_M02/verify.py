"""Doğrulama betiği: Windows PowerShell yol örneklerini gerçekten çalıştırır, kurulum yapmaz."""
import shutil
import json
from pathlib import Path
import subprocess
import sys

BASE = Path(__file__).resolve().parent
LAB = BASE / "lab"
SHELL = shutil.which("powershell") or "powershell.exe"

def invoke(script):
    return subprocess.run([SHELL, "-NoLogo", "-NoProfile", "-NonInteractive", "-Command", script], cwd=LAB, capture_output=True, text=True, encoding="utf-8", errors="strict", timeout=20)

mode = sys.argv[1]
if mode == "observe":
    result = invoke((BASE / "observe.ps1").read_text(encoding="utf-8"))
    print(result.stdout, end="")
    print(result.stderr, end="", file=sys.stderr)
    sys.exit(result.returncode)
elif mode == "analysis":
    import ast
    ast.parse(Path(__file__).read_text(encoding="utf-8"))
    for name in ("observe.ps1", "missing.ps1"):
        target = str(BASE / name)
        result = invoke("$tokens=$null; $errors=$null; [void][System.Management.Automation.Language.Parser]::ParseFile('" + target + "', [ref]$tokens, [ref]$errors); if ($errors.Count -ne 0) { $errors; exit 1 }")
        if result.returncode != 0 or result.stderr:
            raise RuntimeError(repr((result.returncode, result.stdout, result.stderr)))
    print("PASS: Python harness and PowerShell scripts parse")
elif mode == "behavior":
    result = invoke((BASE / "observe.ps1").read_text(encoding="utf-8"))
    if result.returncode != 0 or result.stderr or result.stdout.count("Hedef dosya") != 2 or "Bosluklu yol" not in result.stdout or "kok.txt" not in result.stdout:
        raise RuntimeError(repr((result.returncode, result.stdout, result.stderr)))
    relative = invoke("Get-Content -LiteralPath './notlar/hedef.txt'")
    absolute = invoke("Get-Content -LiteralPath '" + str(LAB / "notlar/hedef.txt") + "'")
    if relative.returncode != 0 or absolute.returncode != 0 or relative.stdout != absolute.stdout or relative.stdout.strip() != "Hedef dosya":
        raise RuntimeError("Absolute and relative path results differ")
    print("PASS: relative/absolute paths, parent navigation, quoted space path")
elif mode == "missing":
    before = {p.relative_to(LAB).as_posix(): p.read_bytes() for p in LAB.rglob("*") if p.is_file()}
    result = invoke((BASE / "missing.ps1").read_text(encoding="utf-8"))
    after = {p.relative_to(LAB).as_posix(): p.read_bytes() for p in LAB.rglob("*") if p.is_file()}
    if result.returncode == 0 or "PathNotFound" not in result.stderr or before != after:
        raise RuntimeError(repr((result.returncode, result.stderr, before == after)))
    print("exit=" + str(result.returncode))
    print(result.stderr, end="")
    print("PASS: missing path rejected; fixture contents unchanged")
else:
    raise ValueError("Unknown mode: " + mode)
