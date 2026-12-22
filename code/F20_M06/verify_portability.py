"""Sentetik taşınabilirlik raporundaki kanıt sınırlarını kontrol eder."""

import json
from pathlib import Path


def decision(case):
    if case["access_gap"]:
        return "blocked"
    evidence = case["evidence"]
    if evidence["target"] != case["target"] or evidence["kind"] != case["kind"]:
        return "pending"
    if evidence["source"] != "real" or evidence["revision"] != case["revision"]:
        return "pending"
    return "failed" if evidence["exit"] != 0 else "verified"


def main():
    path = Path(__file__).with_name("cases.json")
    for case in json.loads(path.read_text(encoding="utf-8")):
        actual = decision(case)
        if actual != case["expected"]:
            raise ValueError(f"{case['id']}: {actual} != {case['expected']}")
        print(f"{case['id']}: {actual}")
    print("PORTABILITY_FIXTURE_OK")


if __name__ == "__main__":
    main()
