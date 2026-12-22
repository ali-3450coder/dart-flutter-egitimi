"""Sentetik iş sonuçlarını zorunlu kanıt matrisiyle karşılaştırır."""

import json
from pathlib import Path


def assess(required, results):
    for target, kind in required:
        matching = [
            row for row in results
            if row["target"] == target and row["kind"] == kind
        ]
        label = f"{target}/{kind}"
        if not matching:
            return f"{label}: eksik"
        if len(matching) > 1:
            return f"{label}: yinelenmiş"
        record = matching[0]
        if record["status"] != "passed" or not record["log"]:
            return f"{label}: kanıt açık"
    return "sentetik matris tamam"


def main():
    source = Path(__file__).with_name("cases.json")
    fixture = json.loads(source.read_text(encoding="utf-8"))
    for case in fixture["cases"]:
        result = assess(fixture["required"], case["results"])
        if result != case["expected"]:
            raise ValueError(f"{case['id']}: {result!r} != {case['expected']!r}")
        print(f"{case['id']}: {result}")
    print("CI_MATRIX_FIXTURE_OK")


if __name__ == "__main__":
    main()
