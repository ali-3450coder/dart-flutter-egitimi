"""FieldLab için yerel SQLite işlem sınırı."""
from base64 import b64decode, b64encode
from contextlib import closing
import json
from pathlib import Path
import sqlite3
import sys


MAX_FILE = 1024 * 1024
MAX_FILES = 16
KINDS = {"note", "task", "experiment"}


def migrate(db):
    db.execute("PRAGMA foreign_keys = ON")
    version = db.execute("PRAGMA user_version").fetchone()[0]
    if version == 3:
        return
    with db:
        db.execute("BEGIN IMMEDIATE")
        version = db.execute("PRAGMA user_version").fetchone()[0]
        if version == 3:
            return
        if version not in (0, 1, 2):
            raise ValueError("Veritabanı sürümü desteklenmiyor.")
        if version == 0:
            db.execute("CREATE TABLE entries (id TEXT PRIMARY KEY NOT NULL, title TEXT NOT NULL)")
        if version < 2:
            db.execute("ALTER TABLE entries ADD COLUMN kind TEXT NOT NULL DEFAULT 'note'")
            db.execute("CREATE TABLE evidence (entry_id TEXT REFERENCES entries(id) NOT NULL, label TEXT NOT NULL)")
        db.execute("""
            CREATE TABLE evidence_files (
                id INTEGER PRIMARY KEY,
                entry_id TEXT NOT NULL REFERENCES entries(id),
                name TEXT NOT NULL,
                content BLOB NOT NULL
            )
        """)
        db.execute("PRAGMA user_version = 3")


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


def file_content(raw):
    if not isinstance(raw, str) or len(raw) > 4 * ((MAX_FILE + 2) // 3):
        raise ValueError("Dosya boyutu sınırı aşıldı.")
    data = b64decode(raw, validate=True)
    if len(data) > MAX_FILE:
        raise ValueError("Dosya boyutu sınırı aşıldı.")
    return data


def filename(raw):
    name = text(raw)
    if len(name) > 160 or name in (".", "..") or "/" in name or "\\" in name:
        raise ValueError("Dosya adı geçersiz.")
    return name


def snapshot(db, *, export=False):
    return {
        "version": 3,
        "entries": [
            {"id": i, "title": t, "kind": k}
            for i, t, k in db.execute("SELECT id, title, kind FROM entries ORDER BY id")
        ],
        "evidence": [
            {"entryId": i, "label": label}
            for i, label in db.execute("SELECT entry_id, label FROM evidence ORDER BY rowid")
        ],
        "files": [
            {"id": i, "entryId": entry_id, "name": name,
             **({"content": b64encode(value).decode("ascii")} if export else {"bytes": len(value)})}
            for i, entry_id, name, value in db.execute(
                "SELECT id, entry_id, name, content FROM evidence_files ORDER BY id"
            )
        ],
    }


def restore(db, data):
    if not isinstance(data, dict) or type(data.get("version")) is not int:
        raise ValueError("Yedek biçimi geçersiz.")
    version = data["version"]
    if version not in (2, 3):
        raise ValueError("Yedek sürümü geçersiz.")
    keys(data, ("version", "entries", "evidence", "files") if version == 3 else
         ("version", "entries", "evidence"))
    files = data.get("files", [])
    if (not isinstance(data["entries"], list) or not isinstance(data["evidence"], list)
            or not isinstance(files, list) or len(files) > MAX_FILES):
        raise ValueError("Yedek listeleri geçersiz.")
    attachments = []
    for row in files:
        keys(row, ("id", "entryId", "name", "content"))
        if type(row["id"]) is not int or not 0 < row["id"] < 2**63:
            raise ValueError("Dosya kimliği geçersiz.")
        attachments.append(
            (row["id"], text(row["entryId"]), filename(row["name"]), file_content(row["content"]))
        )
    entries = [entry(row) for row in data["entries"]]
    links = [evidence(row) for row in data["evidence"]]
    with db:
        db.execute("DELETE FROM evidence_files")
        db.execute("DELETE FROM evidence")
        db.execute("DELETE FROM entries")
        db.executemany("INSERT INTO entries VALUES (?, ?, ?)", entries)
        db.executemany("INSERT INTO evidence VALUES (?, ?)", links)
        db.executemany("INSERT INTO evidence_files VALUES (?, ?, ?, ?)", attachments)


def dispatch(db, command, data):
    if command == "read":
        return snapshot(db)
    if command == "export":
        with db:
            db.execute("BEGIN")
            return snapshot(db, export=True)
    if command == "download":
        keys(data, ("id", "entryId"))
        found = db.execute(
            "SELECT content FROM evidence_files WHERE id = ? AND entry_id = ?",
            (data["id"], data["entryId"]),
        ).fetchone()
        if found is None:
            raise ValueError("Dosya bulunamadı.")
        return {"content": b64encode(found[0]).decode("ascii")}
    if command == "add":
        with db:
            db.execute("INSERT INTO entries VALUES (?, ?, ?)", entry(data))
    elif command == "attach":
        with db:
            db.execute("INSERT INTO evidence VALUES (?, ?)", evidence(data))
    elif command == "attach-file":
        keys(data, ("entryId", "name", "content"))
        with db:
            db.execute("BEGIN IMMEDIATE")
            if db.execute("SELECT count(*) FROM evidence_files").fetchone()[0] >= MAX_FILES:
                raise ValueError("Dosya sayısı sınırı aşıldı.")
            db.execute(
                "INSERT INTO evidence_files(entry_id, name, content) VALUES (?, ?, ?)",
                (text(data["entryId"]), filename(data["name"]), file_content(data["content"])),
            )
    elif command == "remove-file":
        keys(data, ("id", "entryId"))
        with db:
            result = db.execute(
                "DELETE FROM evidence_files WHERE id = ? AND entry_id = ?",
                (data["id"], data["entryId"]),
            )
            if result.rowcount != 1:
                raise ValueError("Dosya bulunamadı.")
    elif command == "resolve":
        keys(data, ("id", "shown", "chosen"))
        with db:
            updated = db.execute(
                "UPDATE entries SET title = ? WHERE id = ? AND title = ?",
                (title(data["chosen"]), text(data["id"]), text(data["shown"])),
            )
            if updated.rowcount != 1:
                raise ValueError("Gösterilen kayıt artık güncel değil.")
    elif command == "restore":
        restore(db, data)
    else:
        raise ValueError("İşlem bilinmiyor.")
    return snapshot(db)


def main():
    path, command = sys.argv[1:]
    try:
        raw = sys.stdin.read(24 * 1024 * 1024 + 1)
        if len(raw) > 24 * 1024 * 1024:
            raise ValueError("İstek boyutu sınırı aşıldı.")
        data = json.loads(raw)
        with closing(sqlite3.connect(Path(path))) as db:
            migrate(db)
            result = dispatch(db, command, data)
    except (ValueError, TypeError, sqlite3.Error, OSError, OverflowError):
        print("Yerel veri işlemi reddedildi.", file=sys.stderr)
        return 1
    print(json.dumps(result, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
