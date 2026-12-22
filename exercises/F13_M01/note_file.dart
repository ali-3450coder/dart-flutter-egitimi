import 'dart:convert';
import 'dart:io';

class NoteFile {
  NoteFile(this.file);
  final File file;

  Future<void> write(String text) async {
    if (text.isEmpty) {
      // Görev: yalnız boşlukları da reddet.
      throw const FormatException('Not boş olamaz.');
    }
    await file.writeAsString(
      jsonEncode({'text': text}),
      encoding: utf8,
      flush: true,
    );
  }

  Future<String?> read() async {
    if (!await file.exists()) return null;
    final decoded = jsonDecode(await file.readAsString(encoding: utf8));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Not nesne olmalı.');
    }
    final text = decoded['text'];
    if (text is! String || text.trim().isEmpty) {
      throw const FormatException('Not metni geçersiz.');
    }
    return text;
  }
}
