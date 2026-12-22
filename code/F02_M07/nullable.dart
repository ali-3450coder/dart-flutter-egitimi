void main() {
  final notes = <String, String?>{'Ada': null, 'Ece': 'Teslim'};
  print(notes['Ada']);
  print(notes['Can']);
  print(notes.containsKey('Ada'));
  print(notes.containsKey('Can'));
  final note = notes['Ece'];
  if (note != null) {
    print(note.length);
  }
  print(notes['Ada'] ?? 'Not yok');
  notes['Ada'] ??= 'Bekliyor';
  notes['Can'] ??= 'Yeni';
  print(notes);
}
