import argparse
import json
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument('cases', type=Path)
args = parser.parse_args()
cases = json.loads(args.cases.read_text(encoding='utf-8'))

def decide(case):
    if case['actor'] is None or case['owner'] is None:
        return 'denied'
    if case['action'] == 'read' and case['actor'] == case['owner']:
        return 'allowed'
    if (
        case['action'] == 'edit'
        and case['actor'] == case['owner']
        and case['actor'] in ('ada',)
    ):
        return 'allowed'
    return 'denied'

failed = False
for case in cases:
    actual = decide(case)
    expected = case['expected']
    print(f"{case['id']}: beklenen={expected}, gözlenen={actual}")
    if actual != expected:
        failed = True
print('Karar matrisi uyuşmadı.' if failed else 'Karar matrisi doğrulandı.')
raise SystemExit(1 if failed else 0)
