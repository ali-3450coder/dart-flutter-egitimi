"""iOS kabul planını sentetik test girdileriyle sınar."""

from pathlib import Path
import json


def evaluate(case):
    if case["kind"] == "provisioning":
        return [
            name
            for name in ("app_id", "signer", "device", "expiry", "entitlements")
            if not case[name]
        ]
    if case["kind"] == "lifecycle":
        draft = None
        for event in case["events"]:
            if event["type"] == "save_confirmed":
                draft = event["value"]
        return draft
    raise ValueError("Bilinmeyen vaka türü.")


def main():
    source = Path(__file__).with_name("cases.json")
    for case in json.loads(source.read_text(encoding="utf-8")):
        result = evaluate(case)
        if result != case["expected"]:
            raise ValueError(f"{case['id']}: {result!r} != {case['expected']!r}")
        print(f"{case['id']}: {result!r}")
    print("IOS_FIXTURE_OK")


if __name__ == "__main__":
    main()
