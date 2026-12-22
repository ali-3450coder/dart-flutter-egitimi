"""Dar Flutter koşum yardımcısı; global ayar değiştirmez, timeout'u hata sayar."""
from __future__ import annotations

import os
import hashlib
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[2]
FLUTTER = Path((os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter'))
BASE = ROOT / 'code/F09_M02/asset_lab'


def run(args: list[str], cwd: Path) -> subprocess.CompletedProcess[str]:
    env = dict(os.environ, CI='true', FLUTTER_SUPPRESS_ANALYTICS='true',
               DART_SUPPRESS_ANALYTICS='true', PYTHONUTF8='1')
    result = subprocess.run([str(FLUTTER), *args], cwd=cwd, env=env,
                            text=True, encoding='utf-8', errors='replace',
                            capture_output=True, timeout=180)
    return result


def ordinary(mode: str, relative: str) -> int:
    project = (ROOT / relative).resolve()
    allowed = {BASE.resolve(), (ROOT / 'exercises/F09_M02').resolve(),
               (ROOT / 'cozumler/F09_M02').resolve()}
    if project not in allowed:
        raise ValueError('Kapsam dışı proje')
    args = {
        'pubget': ['pub', 'get', '--offline'],
        'analyze': ['analyze', '--no-pub', '--fatal-infos'],
        'test': ['test', '--no-pub', '--reporter=expanded'],
    }[mode]
    result = run(args, project)
    print(result.stdout, end='')
    print(result.stderr, end='', file=sys.stderr)
    print(f'FLUTTER {mode}: {relative}; exit={result.returncode}')
    return result.returncode


def clean_fixture(fixture: Path, parent: Path) -> None:
    resolved = fixture.resolve()
    if resolved.parent != parent.resolve() or not resolved.name.startswith('risk_'):
        raise ValueError('Temizlik hedefi doğrulanmadı')
    for delay in (0, 0.25, 0.5, 1, 2, 3):
        if delay:
            time.sleep(delay)
        try:
            if resolved.exists():
                shutil.rmtree(resolved)
            return
        except OSError as error:
            if getattr(error, 'winerror', None) not in {32, 33}:
                raise
    raise RuntimeError(f'Geçici alan kilidi sürüyor: {resolved}')


def risk() -> int:
    source_before = {p.relative_to(BASE).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
                     for p in BASE.rglob('*') if p.is_file()
                     and not any(x in {'.dart_tool', 'build', '.idea'} for x in p.relative_to(BASE).parts)}
    parent = ROOT / 'code/F09_M02/.dart_tool'
    parent.mkdir(exist_ok=True)
    # Yalnız bu modülün geçici çocukları temizlenir, sabit kaynaklar değişmez.
    fixture = Path(tempfile.mkdtemp(prefix='risk_', dir=parent)).resolve()
    try:
        if not fixture.is_relative_to(parent.resolve()):
            raise ValueError('Geçici alan sınırı')
        shutil.copytree(BASE, fixture, dirs_exist_ok=True,
                        ignore=shutil.ignore_patterns('.dart_tool', 'build', '.idea', '*.iml'))
        pubspec = fixture / 'pubspec.yaml'
        original = pubspec.read_text(encoding='utf-8')
        cases = [
            ('indent', original.replace('    sdk: flutter', '\tsdk: flutter', 1),
             ['pub', 'get', '--offline'], 'tab'),
            ('dependency', original.replace('  flutter_lints: ^6.0.0',
                                           '  missing_lesson_dependency: 999.0.0'),
             ['pub', 'get', '--offline'], 'missing_lesson_dependency'),
            ('disk', original.replace('- assets/data/message.txt',
                                      '- assets/data/absent.txt'),
             ['test', '--no-pub', '--reporter=expanded'], 'assets/data/absent.txt'),
        ]
        first = run(['pub', 'get', '--offline'], fixture)
        if first.returncode != 0:
            raise RuntimeError(first.stdout + first.stderr)
        expected_exits = {'indent': 255, 'dependency': 69, 'disk': 1}
        for name, changed, args, text in cases:
            pubspec.write_text(changed, encoding='utf-8')
            result = run(args, fixture)
            combined = result.stdout + result.stderr
            (parent / f'{name}.log').write_text(combined, encoding='utf-8')
            print(f'RISK {name}: exit={result.returncode}; marker={text}')
            # Tam çıkış kodu ve özgün metin birlikte sınanır.
            if result.returncode != expected_exits[name] or text.lower() not in combined.lower():
                raise RuntimeError(combined)
        pubspec.write_text(original, encoding='utf-8')
        repaired_get = run(['pub', 'get', '--offline'], fixture)
        repaired_test = run(['test', '--no-pub', '--reporter=expanded'], fixture)
        if repaired_get.returncode != 0 or repaired_test.returncode != 0:
            raise RuntimeError(repaired_get.stdout + repaired_get.stderr +
                               repaired_test.stdout + repaired_test.stderr)
        source_after = {p.relative_to(BASE).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
                        for p in BASE.rglob('*') if p.is_file()
                        and not any(x in {'.dart_tool', 'build', '.idea'} for x in p.relative_to(BASE).parts)}
        if source_before != source_after:
            raise RuntimeError('Sabit proje kaynakları değişti')
        print('RISK repair: pubget=0; test=0; source unchanged')
    finally:
        clean_fixture(fixture, parent)
    return 0


if __name__ == '__main__':
    try:
        if sys.argv[1] == 'risk':
            code = risk()
        else:
            code = ordinary(sys.argv[1], sys.argv[2])
    except (subprocess.TimeoutExpired, OSError, ValueError, RuntimeError) as error:
        print(f'BLOCKED/FAILED: {error}', file=sys.stderr)
        code = 1
    sys.exit(code)
