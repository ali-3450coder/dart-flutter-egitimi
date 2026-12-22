"""Yalnız sentetik TLS karar girdilerini değerlendirir."""

import json
from pathlib import Path


def decide(case):
    if not all(case[key] is True for key in ("chain", "name", "time")):
        return "tls_rejected"
    if case["pin_required"] and case["presented"] not in case["pins"]:
        return "pin_rejected"
    return "accepted"


def main():
    source = Path(__file__).with_name("cases.json")
    for case in json.loads(source.read_text(encoding="utf-8")):
        decision = decide(case)
        if decision != case["expected"]:
            raise ValueError(f"{case['id']}: {decision}")
        print(f"{case['id']}: {decision}")
    print("TLS_POLICY_FIXTURE_OK")


if __name__ == "__main__":
    main()
