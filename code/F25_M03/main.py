from contextlib import closing
import json
from pathlib import Path
import sqlite3
from tempfile import TemporaryDirectory

from store import export_json, migrate, search


with TemporaryDirectory(prefix="fieldlab-") as work:
    path = Path(work, "fieldlab.sqlite")
    with closing(sqlite3.connect(path)) as db:
        db.executescript(Path(__file__).with_name("v1.sql").read_text(encoding="utf-8"))
        migrate(db)
        with db:
            db.execute("UPDATE entries SET kind = ? WHERE id = ?", ("experiment", "e"))
            db.execute("UPDATE entries SET kind = ? WHERE id = ?", ("task", "t"))
            db.execute("INSERT INTO evidence VALUES (?, ?)", ("e", "Ölçüm"))
    with closing(sqlite3.connect(path)) as db:
        migrate(db)
        assert db.execute("PRAGMA user_version").fetchone() == (2,)
        assert search(db, "%_") == [("n", "Not %_ Türkçe", "note")]
        assert search(db, "_") == [("n", "Not %_ Türkçe", "note")]
        assert search(db, "!") == []
        data = export_json(db)
        assert "Türkçe" in data
        exported = Path(work, "backup.json")
        exported.write_text(data, encoding="utf-8")
        assert json.loads(exported.read_text(encoding="utf-8")) == {
            "version": 2,
            "entries": [
                {"id": "e", "title": "Deney", "kind": "experiment"},
                {"id": "n", "title": "Not %_ Türkçe", "kind": "note"},
                {"id": "t", "title": "Görev", "kind": "task"},
            ],
            "evidence": [{"entryId": "e", "label": "Ölçüm"}],
        }
        try:
            with db:
                db.execute("INSERT INTO evidence VALUES (?, ?)", ("missing", "saha"))
        except sqlite3.IntegrityError:
            assert db.execute("SELECT count(*) FROM evidence").fetchone() == (1,)
        else:
            raise RuntimeError("Sahipsiz kanıt kabul edildi.")
        print("SQLite v2, yeniden açma, arama ve JSON aktarımı doğrulandı.")
