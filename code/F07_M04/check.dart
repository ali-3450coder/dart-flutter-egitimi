import 'cost.dart' as cost;
import 'filter.dart' as filter;
import '../../cozumler/F07_M04/main.dart' as solution;

void check(bool condition, String label) {
  if (!condition) throw StateError(label);
}

bool same(List<int> left, List<int> right) {
  if (left.length != right.length) return false;
  for (var i = 0; i < left.length; i++) {
    if (left[i] != right[i]) return false;
  }
  return true;
}

void main(List<String> args) {
  if (args.contains('risk')) {
    for (final input in <List<int>>[
      [],
      [1],
      [1, 1],
      [3, 1, 3, 2, 1],
    ]) {
      final copy = List<int>.of(input);
      check(same(filter.filterBySet(input, []), []), 'boş izin');
      check(same(filter.filterBySet(input, [99]), []), 'eşleşme yok');
      check(same(input, copy), 'girdi değişti');
    }
    check(
      same(filter.filterBySet([3, 1, 3, 2, 1], [3, 1, 1]), [3, 1, 3, 1]),
      'sıra/tekrar',
    );
    check(filter.frequencies([]).isEmpty, 'boş frekans');
    check(filter.frequencies([1, 1])[1] == 2, 'tekrar sayısı');
    print('risk: boş, eşleşmeyen, tekrar ve girdi korunumu doğrulandı');
    return;
  }
  for (final n in [0, 1, 4, 8, 16, 32]) {
    final values = List<int>.generate(n, (i) => i);
    var total = 0;
    for (var q = 0; q < n; q++) {
      final result = cost.scan(values, -1);
      check(!result.found && result.comparisons == n, 'kaçırma');
      total += result.comparisons;
    }
    check(total == n * n, 'karesel büyüme');
    if (n > 0) {
      check(cost.scan(values, 0).comparisons == 1, 'ilk');
      check(cost.scan(values, n - 1).comparisons == n, 'son');
      check(cost.scan(values, n - 1).found, 'bulma');
    }
  }
  for (final events in <List<int>>[
    [],
    [1],
    [2, 1, 2],
    [3, 1, 3, 2, 1],
  ]) {
    for (final allowed in <List<int>>[
      [],
      [1],
      [2, 1, 1],
      [99],
    ]) {
      final expected = filter.filterByList(events, allowed);
      check(same(filter.filterBySet(events, allowed), expected), 'iki yol');
      check(same(solution.selected(events, allowed), expected), 'çözüm');
    }
  }
  final counts = filter.frequencies([3, 1, 3, 2, 1]);
  check(
    counts.length == 3 && counts[3] == 2 && counts[1] == 2 && counts[2] == 1,
    'öğretilen frekans örneği',
  );
  print('davranış: işlem sayımı, sonuç ve çözüm doğrulandı');
}
