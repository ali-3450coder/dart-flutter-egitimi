from pathlib import Path
import json
import os
import subprocess
import sys
import tempfile
import shutil

def _which_dart():
    """PATH'teki dart Windows'ta dart.bat sarmalayıcısı olabilir; zaman aşımında
    sarmalayıcı öldürülse de asıl dart.exe yaşar. Doğrudan dart.exe'yi tercih et."""
    found = shutil.which('dart')
    if found and found.lower().endswith(('.bat', '.cmd')):
        exe = os.path.join(os.path.dirname(found), 'cache', 'dart-sdk', 'bin', 'dart.exe')
        if os.path.isfile(exe):
            return exe
    return found


ROOT = Path(__file__).resolve().parents[2]
MODULE = ROOT / 'code/F07_M08'
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV = {**os.environ, 'CI': 'true', 'DART_SUPPRESS_ANALYTICS': 'true'}
BUILD = MODULE / '.dart_tool'
BUILD.mkdir(exist_ok=True)

def run(argv):
    result = subprocess.run(argv, cwd=ROOT, env=ENV, capture_output=True,
                            encoding='utf-8', timeout=180)
    if result.returncode or result.stderr:
        raise RuntimeError((argv, result.returncode, result.stdout, result.stderr))
    return result.stdout

def metrics(text):
    data = json.loads(text)
    if data['rounds'] != 2000 or data['result'] != 10000000:
        raise RuntimeError('iş sözleşmesi değişti')
    samples = data['samples_us']
    if len(samples) != 5 or any(type(x) is not int or x < 0 for x in samples):
        raise RuntimeError('ham örnek yapısı')
    if data['median_us'] != sorted(samples)[2]:
        raise RuntimeError('medyan')
    return data

mode = sys.argv[1]
if mode == 'profile':
    output = BUILD / 'profile.json'
    if output.exists(): output.unlink()
    print(run([DART, '--enable-vm-service=0', '--profiler', str(MODULE / 'profile.dart')]))
    data = json.loads(output.read_text(encoding='utf-8'))
    if data['type'] != 'CpuSamples' or data['sampleCount'] != len(data['samples']):
        raise RuntimeError('profil yapısı')
    functions = data['functions']
    for sample in data['samples']:
        for index in sample['stack']:
            if type(index) is not int or not 0 <= index < len(functions):
                raise RuntimeError('stack/function indeksi')
    candidates = [{'name': f['function']['name'], 'inclusive': f['inclusiveTicks'],
                   'exclusive': f['exclusiveTicks']} for f in functions
                  if f.get('resolvedUrl', '').endswith(('/F07_M08/lab.dart', '/F07_M08/workload.dart'))]
    print('SUMMARY ' + json.dumps({'sampleCount':data['sampleCount'], 'candidates':candidates}, ensure_ascii=False))
    print('RAW_CPU_PROFILE ' + json.dumps(data, ensure_ascii=False))
elif mode == 'benchmark':
    print('JIT ' + json.dumps(metrics(run([DART, str(MODULE / 'benchmark.dart')]))))
    with tempfile.TemporaryDirectory(dir=BUILD) as folder:
        exe = str(Path(folder) / 'lab.exe')
        print(run([DART, 'compile', 'exe', str(MODULE / 'benchmark.dart'), '-o', exe]))
        print('AOT ' + json.dumps(metrics(run([exe]))))
elif mode == 'behavior':
    print(run([DART, str(MODULE / 'lab_check.dart')]), end='')
    print(run([DART, 'exercises/F07_M08/contract.dart']), end='')
    metrics(run([DART, str(MODULE / 'benchmark.dart')]))
    print('ham ölçüm ve medyan tutarlılığı doğrulandı; hız eşiği yok')
elif mode == 'risk':
    source = (ROOT / 'cozumler/F07_M08/lab.dart').read_text(encoding='utf-8')
    needle = 'total += value;'
    if source.count(needle) != 1: raise RuntimeError('mutasyon hedefi')
    mutated = source.replace(needle, 'total += value ~/ values.length;').replace('return total ~/ values.length;', 'return total;')
    with tempfile.TemporaryDirectory(dir=BUILD) as folder:
        target = Path(folder)
        (target / 'lab.dart').write_text(mutated, encoding='utf-8')
        (target / 'main.dart').write_text("import 'lab.dart';\nvoid main() { try { if (meanFloor([1,1]) != 1) throw StateError('ortalama sözleşmesi: beklenen=1 gerçek=0'); throw StateError('mutasyon yakalanmadı'); } on StateError catch(e) { if(e.message != 'ortalama sözleşmesi: beklenen=1 gerçek=0') rethrow; print('RED: bölme sırası regresyonu reddedildi'); } }\n", encoding='utf-8')
        print(run([DART, str(target / 'main.dart')]), end='')
    print(run([DART, str(MODULE / 'lab_check.dart')]), end='')
else:
    raise ValueError(mode)
