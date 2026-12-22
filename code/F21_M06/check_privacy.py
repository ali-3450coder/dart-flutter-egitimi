import json
import subprocess
import sys

result = subprocess.run(
    [sys.executable, '-X', 'utf8', '-B', 'emit_events.py'],
    check=True,
    capture_output=True,
    encoding='utf-8',
)
records = [json.loads(line) for line in result.stdout.splitlines()]
expected = [
    {'event': 'document_read', 'outcome': 'allowed'},
    {'event': 'document_read', 'outcome': 'denied'},
]
if records != expected or result.stderr:
    raise SystemExit('Yayımlanan olay kümesi beklenenle eşleşmedi.')
print('LOG_FIELDS_AND_VALUES_VERIFIED')
