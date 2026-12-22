import 'package:sqlite3/sqlite3.dart';

class Book {
  final int id;
  final String title;
  final int pages;
  const Book(this.id, this.title, this.pages);

  factory Book.fromRow(Row row) =>
      Book(row['id'] as int, row['title'] as String, row['pages'] as int);
}

// Bağlantının sahibi çağırandır; repository bağlantıyı kapatmaz.
class BookRepository {
  final Database db;
  BookRepository(this.db);

  void create(int id, String title, int pages) {
    final statement = db.prepare(
      'INSERT INTO book(id, title, pages) VALUES (?, ?, ?)',
    );
    try {
      statement.execute([id, title, pages]);
    } finally {
      statement.close();
    }
  }

  Book? find(int id) {
    final rows = db.select('SELECT id, title, pages FROM book WHERE id = ?', [
      id,
    ]);
    return rows.isEmpty ? null : Book.fromRow(rows.first);
  }

  bool updatePages(int id, int pages) {
    db.execute('UPDATE book SET pages = ? WHERE id = ?', [pages, id]);
    return db.updatedRows == 1;
  }

  bool delete(int id) {
    db.execute('DELETE FROM book WHERE id = ?', [id]);
    return db.updatedRows == 1;
  }

  List<Book> atLeast(int pages) => db
      .select(
        'SELECT id, title, pages FROM book WHERE pages >= ? ORDER BY pages, id',
        [pages],
      )
      .map(Book.fromRow)
      .toList();
}

void createSchema(Database db) {
  db.execute('''
CREATE TABLE book (
  id INTEGER PRIMARY KEY,
  title TEXT NOT NULL CHECK(length(trim(title)) > 0),
  pages INTEGER NOT NULL CHECK(pages > 0)
) STRICT;
''');
}
