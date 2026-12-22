class InputFailure implements Exception {
  final String code;
  final int? line;

  const InputFailure(this.code, {this.line});

  String get diagnostic => line == null ? code : '$code line=$line';
}
