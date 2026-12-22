"""Yerel Windows release, taşınmış kullanım ve ham benchmark kanıtı.
Harici Python paketi/ağ/yönetici ayarı yok. python -X utf8 release_check.py
"""
from pathlib import Path
from datetime import datetime, timezone
import hashlib
import json
import os
import platform
import shutil
import statistics
import subprocess
import sys
import tempfile
import time
import zipfile

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
sys.stderr.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parent
SDK = Path((os.environ.get('DART_BIN') or shutil.which('dart') or 'dart'))
CACHE = ROOT/'.dart_tool'
CORE = ['main.dart', 'fixture_source.dart', 'runner.dart', 'request.dart',
        'parser.dart', 'application.dart', 'analyzer.dart', 'events.dart',
        'lines.dart', 'failure.dart', 'masking.dart']


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def require(condition, label):
    if not condition:
        raise AssertionError(label)


def report(accepted, rejected=0, info=None, warning=0, error=0):
    if info is None:
        info = accepted-warning-error
    return (json.dumps({'accepted': accepted, 'rejected': rejected,
        'matched': info+warning+error,
        'levels': {'info': info, 'warning': warning, 'error': error}},
        separators=(',', ':'))+'\n').encode()


def run(argv, cwd, code=0, out=None, err=b''):
    result = subprocess.run([str(a) for a in argv], cwd=cwd,
        capture_output=True, timeout=120,
        env={**os.environ, "CI": "true", "DART_SUPPRESS_ANALYTICS": "true"})
    require(result.returncode == code, ('exit', result.returncode, result.stderr))
    require(out is None or result.stdout == out, ('stdout', result.stdout))
    require(err is None or result.stderr == err, ('stderr', result.stderr))
    return result


def compile_exe(source, target):
    run([SDK, 'compile', 'exe', ROOT/source, '-o', target], ROOT)
    require(target.is_file(), 'compile output')


def contract(exe, product, cwd):
    """Test oracle sabit v1 değerleridir; ürün parser'ını import etmez."""
    fixture = product/'fixtures'/'acceptance Türkçe.jsonl'
    args = [exe, '--input', 'fixtures/acceptance Türkçe.jsonl']
    clean = '{"level":"info","message":"Türkçe 😀 ogrenci@example.test DEMO_TOKEN"}\n'.encode()
    fixture.write_bytes(clean)
    run(args, cwd, out=report(1))
    run([exe, '--input', fixture], cwd, out=report(1))
    partial = clean+b'{}\n'+b'{"level":"error","message":"demo"}\n'
    fixture.write_bytes(partial)
    first = run(args, cwd, 1, report(2, 1, error=1), b'INVALID_RECORD line=2\n')
    second = run(args, product, 1, report(2, 1, error=1), b'INVALID_RECORD line=2\n')
    require(first.stdout == second.stdout, 'R06 byte repeat')
    run(args+['--level', 'error'], cwd, 1,
        report(2, 1, info=0, error=1), b'INVALID_RECORD line=2\n')
    fixture.write_bytes(b'')
    run(args, cwd, out=report(0))
    fixture.write_bytes(b'{}\n'*25)
    diagnostics = b''.join(f'INVALID_RECORD line={i}\n'.encode() for i in range(1, 21))
    diagnostics += b'DIAGNOSTICS_TRUNCATED\n'
    run(args, cwd, 1, report(0, 25), diagnostics)
    fixture.write_bytes(b'{}\n'+bytes([255]))
    run(args, cwd, 3, b'', b'INVALID_RECORD line=1\nENCODING\n')
    fixture.write_bytes(clean+b'x'*4097)
    run(args, cwd, 3, b'', b'LIMIT\n')
    for path in ['fixtures/missing', 'fixtures', '../outside.jsonl',
                 'fixtures_evil/file', 'fixtures/../../outside.jsonl']:
        run([exe, '--input', path], cwd, 3, b'', b'IO\n')
    run([exe, '--input', '../SECRET', '--input', 'missing'], cwd, 2, b'', b'USAGE\n')
    help_result = run([exe, '--help'], cwd)
    require(b'--input' in help_result.stdout and help_result.stdout.endswith(b'\n'), 'help')
    fixture.write_bytes(clean*100000)
    run(args, cwd, out=report(100000))
    fixture.unlink()


def main():
    require(os.name == 'nt' and platform.machine().lower() in ('amd64', 'x86_64'),
            'Bu yerel paket kapısı Windows x64 gerektirir')
    # Değişmeyen çekirdeğin önceki bağımsız link kanıtı taşınabilir; taklit link yok.
    for name in CORE:
        require(sha(ROOT/name) == sha(ROOT.parent/'F08_M05'/name), 'M05 parity '+name)
    CACHE.mkdir(exist_ok=True)
    release = CACHE/'release'
    release.mkdir(exist_ok=True)
    archive = release/'logscope-windows-x64.zip'
    # TemporaryDirectory yalnız bu modülün doğrulanmış cache çocuğunu temizler.
    with tempfile.TemporaryDirectory(prefix='release_', dir=CACHE) as work:
        temp = Path(work).resolve()
        require(temp.parent == CACHE.resolve(), 'cleanup boundary')
        product = temp/'build product'
        product.mkdir()
        shutil.copytree(ROOT/'fixtures', product/'fixtures',
                        ignore=shutil.ignore_patterns('.dart_tool'))
        compile_exe('main.dart', product/'logscope.exe')
        for name in ['INSTALL.md', 'LICENSE.txt', 'DART_LICENSE.txt', 'DEPENDENCIES.md']:
            shutil.copyfile(ROOT/name, product/name)
        payload = {p.relative_to(product).as_posix(): sha(p)
                   for p in sorted(product.rglob('*')) if p.is_file()}
        (product/'SHA256.json').write_text(json.dumps(payload, indent=2)+'\n', encoding='utf-8')
        with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED) as packed:
            for p in sorted(product.rglob('*')):
                if p.is_file():
                    packed.write(p, p.relative_to(product).as_posix())
        moved = temp/'taşınmış paket'
        with zipfile.ZipFile(archive) as packed:
            require(all(not Path(n).is_absolute() and '..' not in Path(n).parts
                        for n in packed.namelist()), 'zip path boundary')
            packed.extractall(moved)
        hashes = json.loads((moved/'SHA256.json').read_text(encoding='utf-8'))
        require(all(sha(moved/n) == h for n, h in hashes.items()), 'archive integrity')
        # Paket tek başına: kaynak ağacıyla cwd paylaşmaz, Dart SDK çağırmaz.
        unrelated = temp/'unrelated cwd'
        unrelated.mkdir()
        (unrelated/'fixtures').mkdir()
        (unrelated/'fixtures'/'clean.jsonl').write_bytes(b'{}\n')
        for place in [moved, unrelated]:
            run([moved/'logscope.exe', '--input', 'fixtures/clean.jsonl'], place,
                out=report(2, error=1))
        contract(moved/'logscope.exe', moved, unrelated)
        # Eski build fixtures erişimi taşınmış exe için dışarıdadır.
        run([moved/'logscope.exe', '--input', product/'fixtures'/'clean.jsonl'],
            unrelated, 3, b'', b'IO\n')
        print('RELEASE: SHA256 parity; zip integrity; relocated exe; cwd decoy; R01-R08; exits0/1/2/3')
        compile_exe('benchmark.dart', moved/'benchmark.exe')
        row = '{"level":"info","message":"ölçüm 😀 sentetik"}\n'.encode()
        raw = []
        for lines in [1000, 100000]:
            data = row*lines
            sample = moved/'fixtures'/'benchmark.jsonl'
            sample.write_bytes(data)
            require(len(data) <= 10485760, 'benchmark v1 boundary')
            argv = [moved/'benchmark.exe', '--input', 'fixtures/benchmark.jsonl']
            # Her boyut için ayrı süreçte bir ısınma; sonuç rapordan çıkarılır.
            run(argv, unrelated)
            for repetition in range(1, 4):
                before = time.perf_counter_ns()
                result = run(argv, unrelated)
                wall_us = (time.perf_counter_ns()-before)//1000
                measurement = json.loads(result.stdout)
                require(measurement['exit'] == 0 and measurement['stderr'] == '', 'benchmark exit')
                require(measurement['report'].encode() == report(lines), 'benchmark report')
                require(measurement['elapsed_us'] > 0 and measurement['max_rss_bytes'] > 0,
                        'real measurement available')
                measurement.update(lines=lines, bytes=len(data), repetition=repetition,
                                   input_sha256=hashlib.sha256(data).hexdigest(), wall_us=wall_us)
                raw.append(measurement)
        summaries = []
        for lines in [1000, 100000]:
            samples = [m for m in raw if m['lines'] == lines]
            summaries.append({'lines': lines,
                'median_elapsed_us': statistics.median(m['elapsed_us'] for m in samples),
                'median_wall_us': statistics.median(m['wall_us'] for m in samples),
                'min_peak_bytes': min(m['max_rss_bytes'] for m in samples),
                'max_peak_bytes': max(m['max_rss_bytes'] for m in samples)})
        evidence = {'created_utc': datetime.now(timezone.utc).isoformat(),
            'logical_cpu_count': os.cpu_count(), 'processor': platform.processor(),
            'harness_python_sha256': sha(Path(__file__)),
            'protocol': 'AOT; one warmup/size; fresh process/sample; 3 repetitions; no speed gate',
            'host_os': platform.platform(), 'machine': platform.machine(),
            'sdk': run([SDK, '--version'], ROOT, err=None).stdout.decode().strip(),
            'core_sha256': {n: sha(ROOT/n) for n in CORE},
            'benchmark_source_sha256': sha(ROOT/'benchmark.dart'),
            'executable_sha256': sha(moved/'benchmark.exe'),
            'release_zip_sha256': sha(archive),
            'samples': raw, 'summaries': summaries}
        (release/'measurements.json').write_text(json.dumps(evidence, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
        print('BENCHMARK_RAW='+json.dumps(evidence, ensure_ascii=False, separators=(',', ':')))
        print('PACKAGE='+str(archive.relative_to(ROOT)).replace('\\', '/'))


if __name__ == '__main__':
    main()
