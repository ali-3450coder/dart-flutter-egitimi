PRAGMA foreign_keys = ON;
CREATE TABLE author (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL UNIQUE CHECK(length(trim(name)) > 0)
);
CREATE TABLE book (
  id INTEGER PRIMARY KEY,
  author_id INTEGER NOT NULL REFERENCES author(id),
  title TEXT NOT NULL UNIQUE CHECK(length(trim(title)) > 0),
  pages INTEGER NOT NULL CHECK(pages >= 0)
);
