"""Import a minimized LogScope v1 summary into a local SQLite database."""
import argparse
from contextlib import closing
import hashlib
import json
from pathlib import Path
import sqlite3
import sys

FIELDS = ("accepted", "rejected", "matched")
LEVELS = ("info", "warning", "error")
MAX_LINES = 100_000
MAX_BYTES = 512


class InvalidReport(ValueError):
    pass


def unique_object(pairs):
    value = dict(pairs)
    if len(value) != len(pairs):
        raise InvalidReport
    return value


def report_counts(payload):
    if len(payload) > MAX_BYTES:
        raise InvalidReport
    try:
        report = json.loads(payload.decode("utf-8"), object_pairs_hook=unique_object)
    except (UnicodeDecodeError, json.JSONDecodeError, RecursionError):
        raise InvalidReport from None
    if type(report) is not dict or set(report) != {*FIELDS, "levels"}:
        raise InvalidReport
    levels = report["levels"]
    if type(levels) is not dict or set(levels) != set(LEVELS):
        raise InvalidReport
    counts = tuple(report[key] for key in FIELDS) + tuple(levels[key] for key in LEVELS)
    if any(type(count) is not int or not 0 <= count <= MAX_LINES for count in counts):
        raise InvalidReport
    accepted, rejected, matched, *by_level = counts
    if accepted + rejected > MAX_LINES or matched > accepted or sum(by_level) != matched:
        raise InvalidReport
    return counts


def import_report(database, payload):
    counts = report_counts(payload)
    digest = hashlib.sha256(bytes(",".join(map(str, counts)), "ascii")).hexdigest()
    with closing(sqlite3.connect(database)) as db, db:
        db.execute("""
            CREATE TABLE IF NOT EXISTS logscope_summary (
                digest TEXT PRIMARY KEY,
                accepted INTEGER NOT NULL,
                rejected INTEGER NOT NULL,
                matched INTEGER NOT NULL,
                info INTEGER NOT NULL,
                warning INTEGER NOT NULL,
                error INTEGER NOT NULL
            )
        """)
        db.execute("""
            INSERT INTO logscope_summary VALUES (?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT (digest) DO NOTHING
        """, (digest, *counts))
    db.close()
    return digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("database", type=Path)
    args = parser.parse_args()
    try:
        digest = import_report(args.database, sys.stdin.buffer.read(MAX_BYTES + 1))
    except InvalidReport:
        print("INVALID_REPORT", file=sys.stderr)
        return 2
    except (OSError, sqlite3.Error):
        print("STORAGE_ERROR", file=sys.stderr)
        return 3
    print(digest)
    return 0


if __name__ == "__main__":
    sys.exit(main())
