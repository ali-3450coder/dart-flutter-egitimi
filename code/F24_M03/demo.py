import sqlite3
from pathlib import Path


def transfer(db, amount):
    with db:
        db.execute("UPDATE accounts SET balance = balance - ? WHERE id = ?", (amount, 1))
        db.execute("UPDATE accounts SET balance = balance + ? WHERE id = ?", (amount, 2))


def balances(db):
    return [balance for (balance,) in db.execute("SELECT balance FROM accounts ORDER BY id")]


db = sqlite3.connect(":memory:")
try:
    migration = Path(__file__).with_name("001_accounts.sql").read_text(encoding="utf-8")
    db.executescript("BEGIN;\n" + migration + "\nCOMMIT;")
    transfer(db, 4)
    assert balances(db) == [6, 4]
    try:
        transfer(db, 7)
    except sqlite3.IntegrityError:
        assert balances(db) == [6, 4]
    else:
        raise RuntimeError("Geçersiz bakiye kabul edildi.")
    print("SQLite: 6 ve 4 korundu.")
finally:
    db.close()
