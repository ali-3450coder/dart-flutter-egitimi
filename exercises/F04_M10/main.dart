final class GridCell {
  final int row;
  final int column;
  const GridCell(this.row, this.column);

  @override
  bool operator ==(Object other) => identical(this, other);

  @override
  int get hashCode => identityHashCode(this);

  @override
  String toString() => 'GridCell($row, $column)';
}

void main() {
  final first = GridCell(1, 2);
  final second = GridCell(1, 2);
  print(first == second);
  print({first, second}.length);
}
