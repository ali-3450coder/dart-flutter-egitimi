import argparse
import json
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument('inventory', type=Path)
args = parser.parse_args()
components = json.loads(args.inventory.read_text(encoding='utf-8'))

approved_for_exercise = {'MIT', 'Apache-2.0'}
needs_review = False
for component in components:
    license_id = component['license']
    if license_id is None:
        decision = 'Lisans eksik'
    elif license_id not in approved_for_exercise:
        decision = 'Lisans incelenecek'
    else:
        decision = 'Örnek listeye uygun'

    if license_id not in approved_for_exercise:
        needs_review = True

    print(f"{component['required_by']} -> {component['name']} "
          f"{component['version']}: {decision}")

print('Elle inceleme gerekli.' if needs_review else 'Örnek liste denetimi geçti.')
raise SystemExit(1 if needs_review else 0)
