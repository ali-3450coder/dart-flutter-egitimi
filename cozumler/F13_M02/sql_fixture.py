"""Yalnız SQL doğrulama adaptörü; öğrenci Python kaynak düzenlemez."""
import json
from pathlib import Path
import sqlite3
import sys
import tempfile

ROOT = Path(__file__).resolve().parent


def check(condition, message):
    if not condition:
        raise AssertionError(message)


def rejected(connection, sql, values, expected):
    try:
        connection.execute(sql, values)
    except sqlite3.IntegrityError as error:
        check(expected in str(error), f"Yanlış kısıt: {error}")
        return str(error)
    raise AssertionError(f"Kısıt eksik: {expected}")


def main():
    schema = (ROOT / "schema.sql").read_text(encoding="utf-8")
    queries = json.loads((ROOT / "queries.json").read_text(encoding="utf-8"))
    if sys.argv[1:] == ["format"]:
        for name in ["schema.sql", "queries.json", "sql_fixture.py"]:
            raw = (ROOT / name).read_text(encoding="utf-8")
            check(raw.endswith("\n"), "Son satır sonu eksik")
            check(all(line == line.rstrip() for line in raw.splitlines()), "Satır sonu boşluk")
        compile((ROOT / "sql_fixture.py").read_text(encoding="utf-8"), "sql_fixture.py", "exec")
        print("PASS: SQL/JSON/Python whitespace, JSON parse, Python compile")
        return
    with tempfile.TemporaryDirectory(prefix="egitim_f13_m02_") as temp:
        path = Path(temp) / "library.db"
        writer = sqlite3.connect(path, isolation_level=None)
        reader = sqlite3.connect(path, isolation_level=None)
        try:
            writer.execute("PRAGMA journal_mode = DELETE")
            writer.executescript(schema)
            if sys.argv[1:] == ["homework"]:
                writer.execute(queries["insert_author"], (1, "Yaşar"))
                for values in [(10, 1, "Bir", 125), (20, 1, "İki", 200), (30, 1, "Üç", 125)]:
                    writer.execute(queries["insert_book"], values)
                for limit, expected in [(100, [20, 10, 30]), (126, [20]), (201, [])]:
                    actual = [row[0] for row in writer.execute(queries["read_books"], (limit,)).fetchall()]
                    check(actual == expected, f"Sıralama/limit: {limit}; actual={actual}; expected={expected}")
                print("PASS: independent ordering acceptance")
                return
            check(writer.execute("PRAGMA foreign_keys").fetchone() == (1,), "FK etkin olmalı")
            reader.execute("PRAGMA foreign_keys = ON")
            check(reader.execute("PRAGMA foreign_keys").fetchone() == (1,), "İkinci bağlantı FK")
            writer.execute(queries["insert_author"], (1, "Yaşar"))
            writer.execute(queries["insert_book"], (10, 1, "İnce Kitap", 120))
            check(writer.execute(queries["read_books"], (100,)).fetchall() == [(10, "İnce Kitap", "Yaşar", 120)], "JOIN ve filtre")
            check(writer.execute(queries["read_books"], (121,)).fetchall() == [], "Boş sorgu")
            writer.execute(queries["update_pages"], (125, 10))
            check(writer.execute(queries["read_books"], (125,)).fetchall()[0][3] == 125, "Parametreli UPDATE")
            writer.execute(queries["update_pages"], (90, 999))
            check(writer.execute("SELECT COUNT(*) FROM book").fetchone() == (1,), "Olmayan id satır üretmez")
            title = "x'); DROP TABLE author; --"
            writer.execute(queries["insert_book"], (11, 1, title, 30))
            check(writer.execute("SELECT title FROM book WHERE id = ?", (11,)).fetchone() == (title,), "Girdi SQL değil veridir")
            check(writer.execute("SELECT name FROM author WHERE id = ?", (1,)).fetchone() == ("Yaşar",), "Injection girdisi şemayı bozmaz")
            writer.execute(queries["delete_book"], (11,))
            check(writer.execute("SELECT COUNT(*) FROM book").fetchone() == (1,), "Parametreli DELETE")
            messages = []
            messages.append(rejected(writer, queries["insert_book"], (10, 1, "Başka", 20), "UNIQUE constraint failed: book.id"))
            messages.append(rejected(writer, queries["insert_book"], (12, 1, "İnce Kitap", 20), "UNIQUE constraint failed: book.title"))
            messages.append(rejected(writer, queries["insert_book"], (12, 1, None, 20), "NOT NULL constraint failed: book.title"))
            messages.append(rejected(writer, queries["insert_book"], (12, 1, "Boş sayfa", 0), "CHECK constraint failed"))
            messages.append(rejected(writer, queries["insert_author"], (2, " "), "CHECK constraint failed"))
            messages.append(rejected(writer, queries["insert_book"], (12, 999, "Yetim", 10), "FOREIGN KEY constraint failed"))
            rejected(writer, queries["delete_author"], (1,), "FOREIGN KEY constraint failed")
            writer.execute("BEGIN")
            writer.execute(queries["insert_author"], (2, "Ada"))
            writer.execute(queries["insert_book"], (20, 2, "Ağlar", 200))
            check(reader.execute("SELECT COUNT(*) FROM author WHERE id = 2").fetchone() == (0,), "Commit öncesi diğer bağlantı görmez")
            writer.execute("COMMIT")
            check(reader.execute("SELECT COUNT(*) FROM book WHERE id = 20").fetchone() == (1,), "Commit görünür")
            writer.execute("BEGIN")
            writer.execute(queries["insert_author"], (3, "Grace"))
            rejected(writer, queries["insert_book"], (30, 3, "Hatalı", -1), "CHECK constraint failed")
            check(writer.execute("SELECT COUNT(*) FROM author WHERE id = 3").fetchone() == (1,), "Statement hatası önceki statement'ı otomatik geri almaz")
            writer.execute("ROLLBACK")
            check(writer.execute("SELECT COUNT(*) FROM book WHERE id = 30").fetchone() == (0,), "Başarısız çocuk yok")
            check(reader.execute("SELECT COUNT(*) FROM author WHERE id = 3").fetchone() == (0,), "Tüm grup geri alındı")
            writer.execute(queries["delete_book"], (20,))
            writer.execute(queries["delete_author"], (2,))
            check(writer.execute("SELECT COUNT(*) FROM author").fetchone() == (1,), "Önce çocuk sonra ebeveyn silinir")
            print(f"SQLite: {sqlite3.sqlite_version}")
            for message in messages:
                print("EXPECTED: " + message)
        finally:
            reader.close()
            writer.close()
    check(not Path(temp).exists(), "Fixture temizlendi")
    print("PASS: parameterized CRUD, relation, constraints, commit, rollback, isolation, cleanup")


if __name__ == "__main__":
    main()
