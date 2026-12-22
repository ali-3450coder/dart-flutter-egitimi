import sqlite3
from contextlib import closing

from rename import rename


with closing(sqlite3.connect(":memory:")) as db:
    db.executescript("""
        CREATE TABLE labels (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
        CREATE TABLE changes (label_id INTEGER UNIQUE);
        INSERT INTO labels VALUES (1, 'ilk');
    """)
    rename(db, 1, "O'Neil")
    good = db.execute("SELECT name FROM labels").fetchone() == ("O'Neil",)
    good = good and db.execute("SELECT label_id FROM changes").fetchall() == [(1,)]
    try:
        rename(db, 1, "ikinci")
    except sqlite3.IntegrityError:
        good = good and db.execute("SELECT name FROM labels").fetchone() == ("O'Neil",)
    else:
        good = False
    if not good:
        print("İşlem denetimi başarısız.")
        raise SystemExit(1)
    print("İşlem denetimi geçti.")
