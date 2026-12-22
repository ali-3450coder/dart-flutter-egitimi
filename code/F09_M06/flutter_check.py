"""Dar Flutter koşum yardımcısı; global ayar değiştirmez, timeout'u hata sayar."""
from __future__ import annotations

import os
import hashlib
import shutil
import tempfile
import time
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
FLUTTER = Path((os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter'))
BASE = ROOT / 'code/F09_M06/lifecycle_lab'


def run(args: list[str], cwd: Path) -> subprocess.CompletedProcess[str]:
    env = dict(os.environ, CI='true', FLUTTER_SUPPRESS_ANALYTICS='true',
               DART_SUPPRESS_ANALYTICS='true', PYTHONUTF8='1')
    result = subprocess.run([str(FLUTTER), *args], cwd=cwd, env=env,
                            text=True, encoding='utf-8', errors='replace',
                            capture_output=True, timeout=180)
    return result


def ordinary(mode: str, relative: str) -> int:
    project = (ROOT / relative).resolve()
    allowed = {BASE.resolve(), (ROOT / 'exercises/F09_M06').resolve(),
               (ROOT / 'cozumler/F09_M06').resolve()}
    if project not in allowed:
        raise ValueError('Kapsam dışı proje')
    args = {
        'pubget': ['pub', 'get', '--offline'],
        'analyze': ['analyze', '--no-pub', '--fatal-infos'],
        'test': ['test', '--no-pub', '--reporter=expanded'],
        'late': ['test', '--no-pub', '--reporter=expanded', '--plain-name', 'kaldırma sonrası'],
    }[mode]
    result = run(args, project)
    print(result.stdout, end='')
    print(result.stderr, end='', file=sys.stderr)
    print(f'FLUTTER {mode}: {relative}; exit={result.returncode}')
    return result.returncode


def risk() -> int:
    def hashes():
        return {p.relative_to(BASE).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
                for p in BASE.rglob('*') if p.is_file()
                and not any(x in {'.dart_tool', 'build', '.idea'} for x in p.relative_to(BASE).parts)}
    before = hashes()
    parent = ROOT / 'code/F09_M06/.dart_tool'
    parent.mkdir(exist_ok=True)
    fixture = Path(tempfile.mkdtemp(prefix='risk_', dir=parent)).resolve()
    if fixture.parent != parent.resolve() or not fixture.name.startswith('risk_'):
        raise ValueError('Geçici alan sınırı')
    try:
        shutil.copytree(BASE, fixture, dirs_exist_ok=True,
                        ignore=shutil.ignore_patterns('.dart_tool', 'build', '.idea', '*.iml'))
        source = fixture / 'lib/main.dart'
        original = source.read_text(encoding='utf-8')
        if original.count('if (!mounted)') != 1:
            raise RuntimeError('Beklenen tek mounted guard bulunamadı')
        source.write_text(original.replace('if (!mounted)', 'if (false)'), encoding='utf-8')
        prepared = run(['pub', 'get', '--offline'], fixture)
        if prepared.returncode != 0:
            raise RuntimeError(prepared.stdout + prepared.stderr)
        result = run(['test', '--no-pub', '--reporter=expanded', '--plain-name', 'kaldırma sonrası'], fixture)
        combined = result.stdout + result.stderr
        (parent / 'unguarded.log').write_text(combined, encoding='utf-8')
        if result.returncode != 1 or 'setState() called after dispose()' not in combined:
            raise RuntimeError(combined)
        print('RISK unguarded: exit=1; setState() called after dispose()')
        source.write_text(original, encoding='utf-8')
        repaired = run(['test', '--no-pub', '--reporter=expanded', '--plain-name', 'kaldırma sonrası'], fixture)
        if repaired.returncode != 0 or 'All tests passed!' not in repaired.stdout:
            raise RuntimeError(repaired.stdout + repaired.stderr)
        if hashes() != before:
            raise RuntimeError('Sabit kaynak değişti')
        print('RISK repaired: exit=0; source unchanged')
    finally:
        # Yalnız doğrulanmış modül altı risk_ çocuğu; Windows test dosya kilitlerine sınırlı tekrar.
        for delay in (0, 0.25, 0.5, 1, 2, 3):
            if delay:
                time.sleep(delay)
            try:
                if fixture.exists():
                    shutil.rmtree(fixture)
                break
            except OSError as error:
                if getattr(error, 'winerror', None) not in {32, 33}:
                    raise
        if fixture.exists():
            raise RuntimeError('Geçici alan kilidi sürüyor')
    return 0


if __name__ == '__main__':
    try:
        code = risk() if sys.argv[1] == 'risk' else ordinary(sys.argv[1], sys.argv[2])
    except (subprocess.TimeoutExpired, OSError, ValueError, RuntimeError) as error:
        print(f'BLOCKED/FAILED: {error}', file=sys.stderr)
        code = 1
    sys.exit(code)
