"""Dar Flutter koşum yardımcısı; global ayar değiştirmez, timeout'u hata sayar."""
from __future__ import annotations

import os
from pathlib import Path
import subprocess
import sys
import shutil

ROOT = Path(__file__).resolve().parents[2]
FLUTTER = Path((os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter'))
BASE = ROOT / 'code/F09_M04/tree_lab'


def run(args: list[str], cwd: Path) -> subprocess.CompletedProcess[str]:
    env = dict(os.environ, CI='true', FLUTTER_SUPPRESS_ANALYTICS='true',
               DART_SUPPRESS_ANALYTICS='true', PYTHONUTF8='1')
    result = subprocess.run([str(FLUTTER), *args], cwd=cwd, env=env,
                            text=True, encoding='utf-8', errors='replace',
                            capture_output=True, timeout=180)
    return result


def ordinary(mode: str, relative: str) -> int:
    project = (ROOT / relative).resolve()
    allowed = {BASE.resolve(), (ROOT / 'exercises/F09_M04').resolve(),
               (ROOT / 'cozumler/F09_M04').resolve()}
    if project not in allowed:
        raise ValueError('Kapsam dışı proje')
    args = {
        'pubget': ['pub', 'get', '--offline'],
        'analyze': ['analyze', '--no-pub', '--fatal-infos'],
        'test': ['test', '--no-pub', '--reporter=expanded'],
        'remove': ['test', '--no-pub', '--reporter=expanded', '--plain-name', 'farklı kök tipi'],
    }[mode]
    result = run(args, project)
    print(result.stdout, end='')
    print(result.stderr, end='', file=sys.stderr)
    print(f'FLUTTER {mode}: {relative}; exit={result.returncode}')
    return result.returncode


if __name__ == '__main__':
    try:
        code = ordinary(sys.argv[1], sys.argv[2])
    except (subprocess.TimeoutExpired, OSError, ValueError, RuntimeError) as error:
        print(f'BLOCKED/FAILED: {error}', file=sys.stderr)
        code = 1
    sys.exit(code)
