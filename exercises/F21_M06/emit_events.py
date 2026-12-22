import json
from pathlib import Path

events = json.loads(Path('events.json').read_text(encoding='utf-8'))
for event in events:
    event_type = event['event']
    outcome = event['outcome']
    # TODO: İzin verilen olay türünü denetle.
    if event_type not in ():
        continue
    if outcome not in ('allowed', 'denied'):
        continue
    print(json.dumps({'event': event_type, 'outcome': outcome}))
