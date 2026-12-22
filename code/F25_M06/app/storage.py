"""FieldLab için yerel SQLite işlem sınırı."""
from contextlib import closing
import json
from pathlib import Path
import sqlite3
import sys


KINDS = {"note", "task", "experiment"}


def migrate(db):
    db.execute("PRAGMA foreign_keys = ON")
    version = db.execute("PRAGMA user_version").fetchone()[0]
    if version == 2:
        return
    if version not in (0, 1):
        raise ValueError("Sürüm desteklenmiyor.")
    with db:
        db.execute("BEGIN")
        if version == 0:
            db.execute("CREATE TABLE entries (id TEXT PRIMARY KEY NOT NULL, title TEXT NOT NULL)")
        db.execute("ALTER TABLE entries ADD COLUMN kind TEXT NOT NULL DEFAULT 'note'")
        db.execute("CREATE TABLE evidence (entry_id TEXT REFERENCES entries(id) NOT NULL, label TEXT NOT NULL)")
        db.execute("PRAGMA user_version = 2")


def text(value):
    if not isinstance(value, str) or not value.strip():
        raise ValueError("Boş metin kabul edilmez.")
    return value.strip()


def title(value):
    value = text(value)
    if len(value.encode("utf-16-le")) // 2 > 80:
        raise ValueError("Başlık sınırı aşıldı.")
    return value


def keys(value, expected):
    if not isinstance(value, dict) or set(value) != set(expected):
        raise ValueError("Alanlar uyuşmuyor.")


def entry(row):
    keys(row, ("id", "title", "kind"))
    kind = text(row["kind"])
    if kind not in KINDS:
        raise ValueError("Tür geçersiz.")
    return text(row["id"]), title(row["title"]), kind


def evidence(row):
    keys(row, ("entryId", "label"))
    return text(row["entryId"]), text(row["label"])


def snapshot(db):
    return {
        "version": 2,
        "entries": [
            {"id": i, "title": t, "kind": k}
            for i, t, k in db.execute("SELECT id, title, kind FROM entries ORDER BY id")
        ],
        "evidence": [
            {"entryId": i, "label": label}
            for i, label in db.execute("SELECT entry_id, label FROM evidence ORDER BY rowid")
        ],
    }


def restore(db, data):
    keys(data, ("version", "entries", "evidence"))
    if type(data["version"]) is not int or data["version"] != 2:
        raise ValueError("Yedek sürümü geçersiz.")
    if not isinstance(data["entries"], list) or not isinstance(data["evidence"], list):
        raise ValueError("Yedek listeleri geçersiz.")
    entries = [entry(row) for row in data["entries"]]
    links = [evidence(row) for row in data["evidence"]]
    with db:
        db.execute("DELETE FROM evidence")
        db.execute("DELETE FROM entries")
        db.executemany("INSERT INTO entries VALUES (?, ?, ?)", entries)
        db.executemany("INSERT INTO evidence VALUES (?, ?)", links)


def dispatch(db, command, data):
    if command == "read":
        return snapshot(db)
    if command == "add":
        with db:
            db.execute("INSERT INTO entries VALUES (?, ?, ?)", entry(data))
    elif command == "attach":
        with db:
            db.execute("INSERT INTO evidence VALUES (?, ?)", evidence(data))
    elif command == "restore":
        restore(db, data)
    else:
        raise ValueError("İşlem bilinmiyor.")
    return snapshot(db)


def main():
    path, command = sys.argv[1:]
    data = json.loads(sys.stdin.read())
    try:
        with closing(sqlite3.connect(Path(path))) as db:
            migrate(db)
            result = dispatch(db, command, data)
    except (ValueError, TypeError, sqlite3.IntegrityError):
        print("Yerel veri işlemi reddedildi.", file=sys.stderr)
        return 1
    print(json.dumps(result, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
