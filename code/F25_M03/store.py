import json


def migrate(db):
    db.execute("PRAGMA foreign_keys = ON")
    version = db.execute("PRAGMA user_version").fetchone()[0]
    if version == 2:
        return
    if version != 1:
        raise ValueError("Veritabanı sürümü desteklenmiyor.")
    with db:
        db.execute("BEGIN")
        db.execute("ALTER TABLE entries ADD COLUMN kind TEXT NOT NULL DEFAULT 'note'")
        db.execute("""
            CREATE TABLE evidence (
                entry_id TEXT NOT NULL REFERENCES entries(id),
                label TEXT NOT NULL CHECK (length(trim(label)) > 0)
            )
        """)
        db.execute("PRAGMA user_version = 2")


def search(db, term):
    literal = term.replace("!", "!!").replace("%", "!%").replace("_", "!_")
    return db.execute("""
        SELECT id, title, kind FROM entries
        WHERE title LIKE ? ESCAPE '!' ORDER BY id
    """, (f"%{literal}%",)).fetchall()


def export_json(db):
    entries = db.execute("SELECT id, title, kind FROM entries ORDER BY id")
    evidence = db.execute("SELECT entry_id, label FROM evidence ORDER BY rowid")
    return json.dumps({
        "version": 2,
        "entries": [{"id": i, "title": t, "kind": k} for i, t, k in entries],
        "evidence": [{"entryId": i, "label": label} for i, label in evidence],
    }, ensure_ascii=False)
