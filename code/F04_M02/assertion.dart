class DebugRange {
  final int value;

  DebugRange(this.value) : assert(value >= 0, 'Değer negatif olamaz');
}

void main(List<String> args) {
  final value = args.isEmpty ? 0 : int.parse(args.first);
  print(DebugRange(value).value);
}
