from pathlib import Path
import json
import os
import re
import subprocess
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
dart = (os.environ.get('DART_BIN') or _which_dart() or 'dart')

def run(path):
    result = subprocess.run([dart, str(root / path)], capture_output=True,
                            encoding='utf-8', timeout=30,
                            env=dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true'))
    if result.returncode or result.stderr:
        raise RuntimeError((path, result.returncode, result.stderr))
    return result.stdout

def samples(data, key, count, median_key):
    values = data[key]
    if not isinstance(values, list) or len(values) != count:
        raise RuntimeError(('örnek sayısı', data))
    if any(type(value) is not int or value < 0 for value in values):
        raise RuntimeError(('süre türü/aralığı', data))
    measured_median = data[median_key]
    if type(measured_median) is not int or measured_median != sorted(values)[count // 2]:
        raise RuntimeError(('medyan', data))

for attempt in range(3):
    for path, size, count in [('code/F06_M08/benchmark.dart', 300000, 5),
                              ('cozumler/F06_M08/main.dart', 200000, 7)]:
        data = json.loads(run(path))
        if set(data) != {'size', 'repetitions', 'warmups', 'result', 'direct_us',
                         'isolate_us', 'direct_median_us', 'isolate_median_us'}:
            raise RuntimeError(('alanlar', data))
        expected = {'size': size, 'repetitions': count, 'warmups': 2,
                    'result': size * (size + 1) * (2 * size + 1) // 6}
        if any(type(data[key]) is not int or data[key] != value
               for key, value in expected.items()):
            raise RuntimeError(('aynı iş sonucu/metodoloji', data))
        samples(data, 'direct_us', count, 'direct_median_us')
        samples(data, 'isolate_us', count, 'isolate_median_us')
    data = json.loads(run('code/F06_M08/io.dart'))
    if set(data) != {'bytes', 'repetitions', 'read_us', 'median_us', 'cleaned'}:
        raise RuntimeError(('IO alanları', data))
    if (type(data['bytes']) is not int or data['bytes'] != 6400
            or type(data['repetitions']) is not int or data['repetitions'] != 5
            or data['cleaned'] is not True):
        raise RuntimeError(('IO bütünlük/temizlik', data))
    samples(data, 'read_us', 5, 'median_us')
    if list((root / 'code/F06_M08').glob('io_*')):
        raise RuntimeError('geçici IO dizini kaldı')
    if not re.fullmatch(r'sonuç: 500500\nölçüm_us: [0-9]+\n',
                        run('exercises/F06_M08/main.dart')):
        raise RuntimeError('başlangıç sonucu/ölçüm biçimi')
print('PASS: aynı iş, metrik türleri, örnek sayısı, medyan ve IO temizliği (3 tekrar)')
