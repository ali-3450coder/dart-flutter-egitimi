CREATE TABLE book (
  id INTEGER PRIMARY KEY,
  title TEXT NOT NULL,
  pages INTEGER NOT NULL CHECK(pages > 0)
) STRICT;
INSERT INTO book(id, title, pages) VALUES (1, 'İnce Kitap', 125);
PRAGMA user_version = 1;
