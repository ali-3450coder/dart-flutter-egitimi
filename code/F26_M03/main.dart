typedef Event = ({String id, int minute, String source, String tag});

List<Event> timeline(Iterable<Event> rows, String source) {
  final selected = rows.where((row) => row.source == source).toList();
  selected.sort((a, b) {
    final timeOrder = a.minute.compareTo(b.minute);
    return timeOrder == 0 ? a.id.compareTo(b.id) : timeOrder;
  });
  return selected;
}

List<Event> nearby(List<Event> ordered, Event center) {
  return ordered.where((row) {
    return row.id != center.id &&
        row.source == center.source &&
        row.tag == center.tag &&
        (row.minute - center.minute).abs() <= 2;
  }).toList();
}

void main() {
  const center = (id: 'c', minute: 5, source: 'worker', tag: 'bakım');
  const rows = [
    (id: 'b', minute: 4, source: 'worker', tag: 'bakım'),
    (id: 'a', minute: 4, source: 'worker', tag: 'bakım'),
    (id: 'z', minute: 4, source: 'service', tag: 'bakım'),
    center,
  ];
  final ordered = timeline(rows, 'worker');
  print('Zaman çizelgesi: ${ordered.map((row) => row.id).join(', ')}');
  print(
    'İlgili adaylar: ${nearby(ordered, center).map((row) => row.id).join(', ')}',
  );
}
