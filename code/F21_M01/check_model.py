"""Sentetik tehdit modelinin belge kapsamını denetler."""

import json
from pathlib import Path


def assess(row):
    required = ("boundary", "asset", "threat", "control", "owner", "acceptance")
    return [field for field in required if not row.get(field)]


def main():
    source = Path(__file__).with_name("cases.json")
    for row in json.loads(source.read_text(encoding="utf-8")):
        missing = assess(row)
        if missing != row["expected_missing"]:
            raise ValueError(f"{row['id']}: {missing!r}")
        print(f"{row['id']}: {missing!r}")
    print("THREAT_MODEL_FIXTURE_OK")


if __name__ == "__main__":
    main()
