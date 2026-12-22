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


root = Path(__file__).resolve().parents[2]
module = root / 'code/F07_M03'
dart = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
env = dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true')


def run(args):
    result = subprocess.run(args, cwd=root, capture_output=True, encoding='utf-8',
                            timeout=180, env=env)
    if result.returncode != 0 or result.stderr:
        raise RuntimeError((args, result.returncode, result.stdout, result.stderr))
    return result.stdout


def metrics(text):
    data = json.loads(text)
    if data['rounds'] != 10000 or data['result'] != 4796130000:
        raise RuntimeError('iş/girdi değişti')
    for name in ['repeated', 'reuse']:
        samples = data['samples_us'][name]
        if len(samples) != 5 or any(type(x) is not int or x < 0 for x in samples):
            raise RuntimeError('ham örnek hatası')
        if data['median_us'][name] != sorted(samples)[2]:
            raise RuntimeError('medyan hatası')
    return data


mode = sys.argv[1]
if mode == 'profile':
    path = module / '.dart_tool/profile.json'
    if path.exists():
        path.unlink()
    print(run([dart, '--enable-vm-service=0', '--profiler', str(module / 'profile.dart')]))
    data = json.loads(path.read_text(encoding='utf-8'))
    if data['type'] != 'CpuSamples' or data['sampleCount'] != len(data['samples']):
        raise RuntimeError('CPU örnek yapısı hatalı')
    functions = data['functions']
    for sample in data['samples']:
        for index in sample['stack']:
            if type(index) is not int or not 0 <= index < len(functions):
                raise RuntimeError('stack/function eşlemesi bozuk')
    candidates = [{'name': f['function']['name'], 'inclusive': f['inclusiveTicks'],
                   'exclusive': f['exclusiveTicks']} for f in functions
                  if f.get('resolvedUrl', '').endswith('/workload.dart')]
    # Sayı ve oran için başarı eşiği yok; veri yoksa incelemeci aday çıkaramaz.
    print('SUMMARY ' + json.dumps({'sampleCount': data['sampleCount'],
          'samplePeriod': data['samplePeriod'], 'candidates': candidates}, ensure_ascii=False))
    print('RAW_CPU_PROFILE ' + json.dumps(data, ensure_ascii=False))
elif mode == 'benchmark':
    print('JIT ' + json.dumps(metrics(run([dart, str(module / 'benchmark.dart')]))))
    build = module / '.dart_tool'
    build.mkdir(exist_ok=True)
    exe = build / 'benchmark.exe'
    print(run([dart, 'compile', 'exe', str(module / 'benchmark.dart'), '-o', str(exe)]))
    print('AOT ' + json.dumps(metrics(run([str(exe)]))))
elif mode == 'behavior':
    for _ in range(2):
        metrics(run([dart, str(module / 'benchmark.dart')]))
    expected = 'iş doğruluğu, sınırlar ve medyan doğrulandı\n'
    if run([dart, str(module / 'method_check.dart')]) != expected:
        raise RuntimeError('deterministik yöntem denetimi yanlış')
    student = run([dart, 'exercises/F07_M03/main.dart'])
    if not student.startswith('sonuç: 479613000; süre_us: '):
        raise RuntimeError('başlangıç sonucu yanlış')
    if run([dart, 'cozumler/F07_M03/main.dart']) != 'sonuç: 479613000\n':
        raise RuntimeError('çözüm sonucu yanlış')
    print('İş doğruluğu ve ham örnek/medyan yapısı geçti; hız eşiği yok.')
elif mode == 'risk':
    needle = 'return oneRound * rounds;'
    source = (module / 'workload.dart').read_text(encoding='utf-8')
    if source.count(needle) != 1:
        raise RuntimeError('mutasyon hedefi tek değil')
    parent = module / '.dart_tool'
    parent.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=parent) as directory:
        target = Path(directory)
        (target / 'workload.dart').write_text(source.replace(needle, 'return oneRound;', 1), encoding='utf-8')
        checker = """import 'workload.dart';
void main() {
  try {
    if (reuseScan(2) != 959226) throw StateError('iş sonucu yanlış');
    throw StateError('mutasyon yakalanmadı');
  } on StateError catch (error) {
    if (error.message != 'iş sonucu yanlış') rethrow;
    print('RED: hızlı görünen yanlış sonuç reddedildi');
  }
}
"""
        (target / 'main.dart').write_text(checker, encoding='utf-8')
        if run([dart, str(target / 'main.dart')]) != 'RED: hızlı görünen yanlış sonuç reddedildi\n':
            raise RuntimeError('mutasyon kontrolü yanlış')
    print('RED: hızlı görünen yanlış sonuç reddedildi')
    print(run([dart, str(module / 'method_check.dart')]), end='')
else:
    raise ValueError(mode)
