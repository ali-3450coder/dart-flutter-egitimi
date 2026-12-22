final class GridCell {
  final int row;
  final int column;
  const GridCell(this.row, this.column);

  @override
  bool operator ==(Object other) =>
      other is GridCell && row == other.row && column == other.column;

  @override
  int get hashCode => Object.hash(row, column);

  @override
  String toString() => 'GridCell($row, $column)';
}

void main() {
  final first = GridCell(1, 2);
  final second = GridCell(1, 2);
  print(first == second);
  print({first, second}.length);
}
