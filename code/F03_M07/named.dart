({int total, String label}) summarize(String label, int price, int count) {
  return (total: price * count, label: label);
}

void main() {
  final result = summarize('Çay', 4, 3);
  print(result.total);
  final (label: name, total: amount) = result;
  print('$name: $amount');
  final (:label, :total) = result;
  print('$label: $total');
  var left = 1;
  var right = 2;
  (left, right) = (right, left);
  print('$left $right');
  print(result == (label: 'Çay', total: 12));
}
