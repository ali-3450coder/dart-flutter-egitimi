void main() {
  var step = 1;
  final advance = (int value) => value + step;
  print(advance(10));
  step = 5;
  print(advance(10));

  final label = 'Dış';
  void showInner() {
    final label = 'İç';
    print(label);
  }

  showInner();
  print(label);
}
